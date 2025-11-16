using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNetCore.Identity;

namespace HabiTechs.Modules.Community.Models;

// Esta es la tabla que guarda los anuncios
public class Announcement
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(100)]
    public string Title { get; set; }

    [Required]
    public string Content { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Quién publicó esto (Debe ser un Admin)
    [Required]
    public string AuthorId { get; set; }

    [ForeignKey("AuthorId")]
    public IdentityUser Author { get; set; }
}