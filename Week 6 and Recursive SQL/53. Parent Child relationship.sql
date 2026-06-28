-- Day 19: Parent-Child Relationship (Category Path)
-- Goal: Construct an absolute visual folder path line (e.g., Electronics > Laptops > Gaming Laptops).

SQL
WITH CategoryPath AS (
    -- Anchor: Root categories
    SELECT category_id, category_name, parent_category_id,
           CAST(category_name AS VARCHAR(MAX)) AS full_path
    FROM categories
    WHERE parent_category_id IS NULL
    
    UNION ALL
    
    -- Recursive Step: Concat subcategory strings
    SELECT c.category_id, c.category_name, c.parent_category_id,
           CAST(cp.full_path + ' > ' + c.category_name AS VARCHAR(MAX))
    FROM categories c
    JOIN CategoryPath cp ON c.parent_category_id = cp.category_id
)
SELECT category_id, full_path FROM CategoryPath;