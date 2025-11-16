using System.ComponentModel.DataAnnotations;

namespace HabiTechs.Modules.Access.DTOs;

public class CreateVisitDto
{
    [Required]
    public string VisitorName { get; set; }
}