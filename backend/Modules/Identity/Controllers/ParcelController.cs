// --- USINGS CORREGIDOS ---
using System.Security.Claims;
using HabiTechs.Core.Data;
using HabiTechs.Modules.Access.DTOs;
using HabiTechs.Modules.Access.Hubs;
using HabiTechs.Modules.Access.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;

// --- NAMESPACE CORREGIDO ---
namespace HabiTechs.Modules.Access.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize] 
public class ParcelController : ControllerBase
{
    private readonly AppDbContext _context;
    private readonly UserManager<IdentityUser> _userManager;
    private readonly IHubContext<AccessHub> _hubContext;

    public ParcelController(AppDbContext context, UserManager<IdentityUser> userManager, IHubContext<AccessHub> hubContext)
    {
        _context = context;
        _userManager = userManager;
        _hubContext = hubContext;
    }
    
    [HttpGet("my-parcels")]
    [Authorize(Roles = "Residente")]
    public async Task<ActionResult<IEnumerable<ParcelDto>>> GetMyParcels()
    {
        var residentId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        var parcels = await _context.Parcels
            .Where(p => p.ResidentId == residentId)
            .OrderByDescending(p => p.ReceivedAt)
            .Select(p => new ParcelDto
            {
                Id = p.Id,
                Description = p.Description,
                ReceivedBy = p.ReceivedBy,
                ReceivedAt = p.ReceivedAt,
                IsPickedUp = p.PickedUpAt != null
            })
            .ToListAsync();
        return Ok(parcels);
    }
    
    [HttpPost("register")]
    [Authorize(Roles = "Guardia")]
    public async Task<IActionResult> RegisterParcel(CreateParcelDto createParcelDto)
    {
        var resident = await _userManager.FindByEmailAsync(createParcelDto.ResidentEmail);
        if (resident == null)
        {
            return BadRequest("No se encontró un residente con ese email.");
        }
        
        var guardEmail = User.FindFirstValue(ClaimTypes.Email);

        var parcel = new Parcel
        {
            ResidentId = resident.Id,
            Description = createParcelDto.Description,
            ReceivedBy = guardEmail ?? "Guardia",
            ReceivedAt = DateTime.UtcNow
        };

        await _context.Parcels.AddAsync(parcel);
        await _context.SaveChangesAsync();
        
        await _hubContext.Clients.User(resident.Id).SendAsync(
            "ParcelReceived",
            $"Tienes un nuevo paquete: {parcel.Description}"
        );

        return CreatedAtAction(nameof(GetMyParcels), new { id = parcel.Id }, parcel);
    }
    
    [HttpPut("{id}/pickup")]
    [Authorize(Roles = "Guardia")]
    public async Task<IActionResult> MarkAsPickedUp(Guid id)
    {
        var parcel = await _context.Parcels.FindAsync(id);
        if (parcel == null)
        {
            return NotFound("Paquete no encontrado.");
        }

        if (parcel.PickedUpAt != null)
        {
            return BadRequest("Este paquete ya fue recogido.");
        }

        parcel.PickedUpAt = DateTime.UtcNow;
        _context.Parcels.Update(parcel);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Paquete marcado como recogido." });
    }
}