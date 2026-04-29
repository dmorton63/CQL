-- Test 15: LEFT JOIN showing users WITHOUT orders (ORDER BY non-selected column u.Id)
SELECT u.FirstName, u.LastName, o.Product
FROM Users AS u LEFT JOIN Orders AS o ON u.Id = o.UserId
ORDER BY u.Id;
