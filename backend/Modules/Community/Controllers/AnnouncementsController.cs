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
public class AnnouncementsController : ControllerBase
{
    private readonly AppDbContext _context;

    public AnnouncementsController(AppDbContext context)
    {
        _context = context;
    }
    
    [HttpGet]
    [Authorize(Roles = "Residente,Guardia,Admin")]
    public async Task<ActionResult<IEnumerable<AnnouncementDto>>> GetAnnouncements()
    {
        var announcements = await _context.Announcements
            .Include(a => a.Author)
            .OrderByDescending(a => a.CreatedAt)
            .Select(a => new AnnouncementDto
            {
                Id = a.Id,
                Title = a.Title,
                Content = a.Content,
                CreatedAt = a.CreatedAt,
                AuthorEmail = a.Author.Email
            })
            .ToListAsync();
        
        return Ok(announcements);
    }
    
    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<AnnouncementDto>> CreateAnnouncement(CreateAnnouncementDto createDto)
    {
        var authorId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        
        var newAnnouncement = new Announcement
        {
            Title = createDto.Title,
            Content = createDto.Content,
            AuthorId = authorId,
            CreatedAt = DateTime.UtcNow
        };

        await _context.Announcements.AddAsync(newAnnouncement);
        await _context.SaveChangesAsync();
        
        var resultDto = new AnnouncementDto
        {
            Id = newAnnouncement.Id,
            Title = newAnnouncement.Title,
            Content = newAnnouncement.Content,
            CreatedAt = newAnnouncement.CreatedAt,
            AuthorEmail = User.FindFirstValue(ClaimTypes.Email)
        };
        
        return CreatedAtAction(nameof(GetAnnouncements), new { id = resultDto.Id }, resultDto);
    }
}