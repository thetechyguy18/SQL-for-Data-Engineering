Day 20: Graph Traversal Basics (Flight Path Generation)
Goal: Trace multi-city travel routes and track aggregate trip expenses.

SQL
WITH FlightPaths AS (
    -- Anchor: Direct Flights starting out from New York
    SELECT origin, destination, cost,
           CAST(origin + ' -> ' + destination AS VARCHAR(MAX)) AS total_route
    FROM flights
    WHERE origin = 'New York'
    
    UNION ALL
    
    -- Recursive Step: Connect connecting flights
    SELECT fp.origin, f.destination, fp.cost + f.cost,
           CAST(fp.total_route + ' -> ' + f.destination AS VARCHAR(MAX))
    FROM flights f
    JOIN FlightPaths fp ON f.origin = fp.destination
)
SELECT total_route, cost AS total_cost FROM FlightPaths;