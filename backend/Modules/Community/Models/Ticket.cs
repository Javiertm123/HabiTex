using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNetCore.Identity;

namespace HabiTechs.Modules.Community.Models;

public enum TicketStatus
{
    Open,       // Abierto, recién creado
    InProgress, // En progreso, Admin lo está revisando
    Closed      // Cerrado, solucionado
}

public class Ticket
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(100)]
    public string Title { get; set; }

    [Required]
    public string Description { get; set; }

    public TicketStatus Status { get; set; } = TicketStatus.Open;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? ClosedAt { get; set; }

    // Quién reportó el ticket (Residente)
    [Required]
    public string RequesterId { get; set; }
    
    [ForeignKey("RequesterId")]
    public IdentityUser Requester { get; set; }
    
    // (Opcional, para el plan: subida de fotos a S3/Blob)
    // public string? ImageUrl { get; set; }
}