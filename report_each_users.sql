EXPLAIN
SELECT 
  username,
  cnt_leans_books,
  cnt_book_in_use,
  first_book_in_use,
  last_book_in_use
FROM (
SELECT
  u.username,
  COUNT(l.id) OVER (PARTITION BY u.username) AS cnt_leans_books,
  COUNT(
    CASE
      WHEN
      l.return_date IS NULL 
      THEN 1
      END
      ) OVER (PARTITION BY u.username) AS cnt_book_in_use,
  first_value(b.title ) OVER (PARTITION BY u.username ORDER BY l.loan_date) AS first_book_in_use,
  last_value(b.title) OVER (PARTITION BY u.username ORDER BY l.loan_date) AS last_book_in_use,
  row_number() OVER (PARTITION BY u.username ORDER BY l.loan_date) AS rn
FROM loans l 
RIGHT JOIN users u ON l.user_id = u.id 
JOIN books b ON l.book_id = b.id 
JOIN authors a ON b.author_id = a.id
) AS user_summ
WHERE rn = 1


CREATE INDEX IF NOT EXISTS inx_author_id ON books (author_id)