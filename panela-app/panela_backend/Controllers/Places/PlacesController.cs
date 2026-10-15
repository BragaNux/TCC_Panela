using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Places;
using Panela.Api.Services.Places;

namespace Panela.Api.Controllers.Places;

[ApiController]
[Route("api/places")]
[Authorize]
public class PlacesController : ControllerBase
{
    private readonly PlaceService _places;
    public PlacesController(PlaceService places) { _places = places; }

    /// <summary>
    /// Sugestões pro "Local" do evento (OpenStreetMap). Só sugere: o app
    /// grava o texto que a pessoa escolher ou digitar.
    /// </summary>
    [HttpGet("search")]
    public async Task<ActionResult<List<PlaceSuggestionDto>>> Search([FromQuery] string? q, CancellationToken ct)
    {
        var query = q?.Trim() ?? "";
        if (query.Length < 3) return Ok(new List<PlaceSuggestionDto>());
        if (query.Length > 120) query = query[..120];
        return Ok(await _places.SearchAsync(query, ct));
    }
}
