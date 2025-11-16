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
public class AccessController : ControllerBase
{
    private readonly AppDbContext _context;
    private readonly UserManager<IdentityUser> _userManager;
    private readonly IHubContext<AccessHub> _hubContext;

    public AccessController(AppDbContext context, UserManager<IdentityUser> userManager, IHubContext<AccessHub> hubContext)
    {
        _context = context;
        _userManager = userManager;
        _hubContext = hubContext;
    }
    
    [HttpPost("visit/generate-qr")]
    [Authorize(Roles = "Residente")]
    public async Task<IActionResult> GenerateVisitQr(CreateVisitDto createVisitDto)
    {
        var residentId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (residentId == null)
        {
            return Unauthorized("Usuario no encontrado.");
        }

        var visit = new Visit
        {
            ResidentId = residentId,
            VisitorName = createVisitDto.VisitorName,
            QrCodeToken = Guid.NewGuid().ToString("N"),
            Status = VisitStatus.Approved,
            CreatedAt = DateTime.UtcNow
        };

        await _context.Visits.AddAsync(visit);
        await _context.SaveChangesAsync();
        
        return Ok(new { qrCode = visit.QrCodeToken });
    }
    
    [HttpPost("visit/check-in")]
    [Authorize(Roles = "Guardia")]
    public async Task<IActionResult> CheckInVisit(CheckInDto checkInDto)
    {
        var visit = await _context.Visits
            .FirstOrDefaultAsync(v => v.QrCodeToken == checkInDto.QrCodeToken && v.Status == VisitStatus.Approved);

        if (visit == null)
        {
            return BadRequest("QR inválido o ya utilizado.");
        }
        
        visit.Status = VisitStatus.CheckedIn;
        visit.CheckedInAt = DateTime.UtcNow;
        _context.Visits.Update(visit);
        await _context.SaveChangesAsync();
        
        await _hubContext.Clients.User(visit.ResidentId).SendAsync(
            "VisitArrived", 
            $"Tu visita '{visit.VisitorName}' ha llegado."
        );

        return Ok(new { message = $"Check-in de '{visit.VisitorName}' exitoso." });
    }
}