package.path = "./?.lua;./?/init.lua;" .. package.path
local M = require("pql_conversion_report")
local fails = 0
local function check(name, ok) print((ok and "ok   " or "FAIL ") .. name); if not ok then fails = fails + 1 end end
local function near(a, b) return math.abs(a - b) < 1e-9 end

local rows = M.from_csv("source,signups,pqls,paid\na,100,20,5\nb,100,10,1\na,100,10,0\n")
check("rows merged by source", #rows == 2 and rows[1].source == "a" and rows[1].signups == 200)
check("rates", near(rows[1].signup_to_pql, 0.15) and near(rows[1].pql_to_paid, 5 / 30) and near(rows[1].signup_to_paid, 0.025))
check("sorted by signup to paid", rows[1].signup_to_paid >= rows[2].signup_to_paid)
local t = M.total(rows)
check("total", t.signups == 300 and t.pqls == 40 and t.paid == 6)
check("zero signups does not divide", M.from_csv("source,signups,pqls,paid\nz,0,0,0\n")[1].signup_to_paid == 0)
check("narrowing enforced", not pcall(M.from_csv, "source,signups,pqls,paid\nz,5,6,0\n"))
check("missing column", not pcall(M.from_csv, "source,signups\nz,5\n"))
os.exit(fails == 0 and 0 or 1)
