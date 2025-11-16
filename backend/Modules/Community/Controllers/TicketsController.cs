// --- USINGS CORREGIDOS ---
using HabiTechs.Core.Data;
using HabiTechs.Modules.Community.DTOs;
using HabiTechs.Modules.Community.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

// --- NAMESPACE CORREGIDO ---
namespace HabiTechs.Modules.Community.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TicketsController : ControllerBase
{
    private readonly AppDbContext _context;

    public TicketsController(AppDbContext context)
    {
        _context = context;
    }
    
    [HttpGet("my-tickets")]
    [Authorize(Roles = "Residente")]
    public async Task<ActionResult<IEnumerable<TicketDto>>> GetMyTickets()
    {
        var residentId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        var tickets = await _context.Tickets
            .Include(t => t.Requester)
            .Where(t => t.RequesterId == residentId)
            .OrderByDescending(t => t.CreatedAt)
            .Select(t => new TicketDto
            {
                Id = t.Id,
                Title = t.Title,
                Description = t.Description,
                Status = t.Status.ToString(),
                CreatedAt = t.CreatedAt,
                ClosedAt = t.ClosedAt,
                RequesterEmail = t.Requester.Email
            })
            .ToListAsync();
        
        return Ok(tickets);
    }
    
    [HttpGet]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<IEnumerable<TicketDto>>> GetAllTickets()
    {
        var tickets = await _context.Tickets
            .Include(t => t.Requester)
            .OrderByDescending(t => t.Status == TicketStatus.Open)
            .ThenByDescending(t => t.CreatedAt)
            .Select(t => new TicketDto
            {
                Id = t.Id,
                Title = t.Title,
                Description = t.Description,
                Status = t.Status.ToString(),
                CreatedAt = t.CreatedAt,
                ClosedAt = t.ClosedAt,
                RequesterEmail = t.Requester.Email
            })
            .ToListAsync();
        
        return Ok(tickets);
    }
    
    [HttpPost]
    [Authorize(Roles = "Residente")]
    public async Task<ActionResult<TicketDto>> CreateTicket(CreateTicketDto createDto)
    {
        var residentId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        
        var newTicket = new Ticket
        {
            Title = createDto.Title,
            Description = createDto.Description,
            RequesterId = residentId,
            Status = TicketStatus.Open,
            CreatedAt = DateTime.UtcNow
        };

        await _context.Tickets.AddAsync(newTicket);
        await _context.SaveChangesAsync();

        var resultDto = new TicketDto
        {
            Id = newTicket.Id,
            Title = newTicket.Title,
            Description = newTicket.Description,
            Status = newTicket.Status.ToString(),
            CreatedAt = newTicket.CreatedAt,
            RequesterEmail = User.FindFirstValue(ClaimTypes.Email)
        };
        
        return CreatedAtAction(nameof(GetMyTickets), new { id = resultDto.Id }, resultDto);
    }
    
    [HttpPut("{id}/close")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> CloseTicket(Guid id)
    {
        var ticket = await _context.Tickets.FindAsync(id);
        if (ticket == null)
        {
            return NotFound("Ticket no encontrado.");
        }

        if (ticket.Status == TicketStatus.Closed)
        {
            return BadRequest("Este ticket ya fue cerrado.");
        }

        ticket.Status = TicketStatus.Closed;
        ticket.ClosedAt = DateTime.UtcNow;
        
        _context.Tickets.Update(ticket);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Ticket marcado como cerrado." });
    }
}