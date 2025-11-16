using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNetCore.Identity;

namespace HabiTechs.Modules.Access.Models;

public enum VisitStatus
{
    Pending,
    Approved,
    CheckedIn,
    Denied
}

public class Visit
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public string VisitorName { get; set; }

    // Enlace al usuario residente que la crea
    [Required]
    public string ResidentId { get; set; }
    [ForeignKey("ResidentId")]
    public IdentityUser Resident { get; set; }
    
    public string QrCodeToken { get; set; } // El token único para el QR
    public VisitStatus Status { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? CheckedInAt { get; set; }
}