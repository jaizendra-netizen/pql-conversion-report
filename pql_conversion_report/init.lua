-- Signup > product-qualified lead > paid conversion by source.
local M = {}

local function split(line)
  local out = {}
  for field in (line .. ","):gmatch("([^,]*),") do out[#out + 1] = field:match("^%s*(.-)%s*$") end
  return out
end

local function rate(a, b)
  if b == 0 then return 0 end
  return a / b
end

-- text: CSV with columns source, signups, pqls, paid. Rows for one source are added together.
function M.from_csv(text)
  local head, idx, order, by = nil, {}, {}, {}
  for raw in text:gmatch("[^\r\n]+") do
    local line = raw
    if line:match("%S") then
      local cells = split(line)
      if not head then
        head = cells
        for i, h in ipairs(head) do idx[h] = i end
        for _, need in ipairs({ "source", "signups", "pqls", "paid" }) do
          if not idx[need] then error("missing column: " .. need) end
        end
      else
        local name = cells[idx.source]
        local s, p, d = tonumber(cells[idx.signups]), tonumber(cells[idx.pqls]), tonumber(cells[idx.paid])
        if not (s and p and d) then error("non-numeric count for " .. tostring(name)) end
        if p > s or d > p then error("counts must narrow: signups >= pqls >= paid (" .. tostring(name) .. ")") end
        if not by[name] then
          by[name] = { source = name, signups = 0, pqls = 0, paid = 0 }
          order[#order + 1] = name
        end
        local r = by[name]
        r.signups, r.pqls, r.paid = r.signups + s, r.pqls + p, r.paid + d
      end
    end
  end
  local rows = {}
  for _, n in ipairs(order) do rows[#rows + 1] = by[n] end
  for _, r in ipairs(rows) do
    r.signup_to_pql, r.pql_to_paid, r.signup_to_paid = rate(r.pqls, r.signups), rate(r.paid, r.pqls), rate(r.paid, r.signups)
  end
  table.sort(rows, function(a, b)
    if a.signup_to_paid ~= b.signup_to_paid then return a.signup_to_paid > b.signup_to_paid end
    return a.source < b.source
  end)
  return rows
end

function M.total(rows)
  local t = { source = "ALL", signups = 0, pqls = 0, paid = 0 }
  for _, r in ipairs(rows) do t.signups, t.pqls, t.paid = t.signups + r.signups, t.pqls + r.pqls, t.paid + r.paid end
  t.signup_to_pql, t.pql_to_paid, t.signup_to_paid = rate(t.pqls, t.signups), rate(t.paid, t.pqls), rate(t.paid, t.signups)
  return t
end

function M.render(rows)
  local out = { string.format("%-18s %8s %6s %6s %12s %12s %13s", "source", "signups", "pqls", "paid", "signup>pql", "pql>paid", "signup>paid") }
  local function line(r)
    out[#out + 1] = string.format("%-18s %8d %6d %6d %11.1f%% %11.1f%% %12.1f%%", r.source, r.signups, r.pqls, r.paid,
      r.signup_to_pql * 100, r.pql_to_paid * 100, r.signup_to_paid * 100)
  end
  for _, r in ipairs(rows) do line(r) end
  line(M.total(rows))
  return table.concat(out, "\n") .. "\n"
end

return M
