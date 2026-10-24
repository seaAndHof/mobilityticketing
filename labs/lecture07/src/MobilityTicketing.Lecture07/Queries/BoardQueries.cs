using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using MobilityTicketing.Lecture07.Contracts;
using MobilityTicketing.Lecture07.Data;

namespace MobilityTicketing.Lecture07.Queries;

public static class BoardQueries
{
    public static Task<List<RouteOverviewDto>> LiveBoardAsync(LectureDbContext db, TimeWindow window, CancellationToken ct)
    {
        var (from, to) = (window.FromUtc, window.ToUtc);
        return db.Routes
            .OrderBy(r => r.Id)
            .Select(r => new RouteOverviewDto(
                r.Id,
                r.Name,
                r.Trips.Count(t => t.Status == "Scheduled" && t.DepartureUtc >= from && t.DepartureUtc < to),
                r.Trips
                    .Where(t => t.Status == "Scheduled" && t.DepartureUtc >= from && t.DepartureUtc < to)
                    .Min(t => (DateTime?)t.DepartureUtc)))
            .ToListAsync(ct);
    }

    public static async Task<PublishedSnapshot?> PlanAsync(LectureDbContext db, string id, CancellationToken ct)
    {
        var plans = await db.Database
            .SqlQuery<string>($"select plan::text as \"Value\" from lab07.published_plans where id = {id}")
            .ToListAsync(ct);
        return plans.Count == 0 ? null : JsonSerializer.Deserialize<PublishedSnapshot>(plans[0]);
    }
}
