using System.Diagnostics;
using System.Text.Json;
using StackExchange.Redis;

var request = new SearchRequest("CPH", "STOP-NORREPORT", "STOP-AIRPORT",
    DateTimeOffset.Parse("2026-10-02T06:00:00Z"),
    DateTimeOffset.Parse("2026-10-02T07:00:00Z"));
var key = $"search:LAB06:{request.CityId}:{request.FromStopId}:{request.ToStopId}:{request.Start:O}:{request.End:O}";

using var redis = await ConnectionMultiplexer.ConnectAsync(new ConfigurationOptions
{
    EndPoints = { "127.0.0.1:6379" },
    AbortOnConnectFail = false,
    BacklogPolicy = BacklogPolicy.FailFast
});
var cache = redis.GetDatabase();
var source = new MongoJourneySearch();
var watch = Stopwatch.StartNew();

string? json = null;
try
{
    json = await cache.StringGetAsync(key);
}
catch (Exception e) when (e is RedisException or TimeoutException)
{
    Console.WriteLine("cache unavailable");
}

if (json is null)
{
    Console.WriteLine("miss");
    json = JsonSerializer.Serialize(await source.Fetch(request));
    try
    {
        await cache.StringSetAsync(key, json, TimeSpan.FromSeconds(20));
    }
    catch (Exception e) when (e is RedisException or TimeoutException)
    {
        Console.WriteLine("cache write failed");
    }
}
else
{
    Console.WriteLine("hit");
}

var trips = JsonSerializer.Deserialize<List<Journey>>(json)!.Select(j => j.TripId);
Console.WriteLine($"key: {key}");
Console.WriteLine($"trips: {string.Join(", ", trips)}");
Console.WriteLine($"MongoDB calls: {source.Calls}, {watch.ElapsedMilliseconds} ms");
