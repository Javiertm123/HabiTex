using System.ComponentModel.DataAnnotations;

namespace HabiTechs.Modules.Access.DTOs;

public class CheckInDto
{
    [Required]
    public string QrCodeToken { get; set; }
}