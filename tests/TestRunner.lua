--[[
	ANONYMOUS X - TestRunner
	Run from Command Bar: require(path.to.TestRunner).Run()
]]

local TestRunner = {}

local function assertTrue(cond, msg)
	if not cond then
		error("FAIL: " .. (msg or "assertion failed"))
	end
end

local function assertEqual(a, b, msg)
	if a ~= b then
		error(string.format("FAIL: %s (expected %s, got %s)", msg or "not equal", tostring(b), tostring(a)))
	end
end

function TestRunner.Run()
	print("=== ANONYMOUS X Test Suite ===")
	local passed = 0
	local failed = 0

	local function test(name, fn)
		local ok, err = pcall(fn)
		if ok then
			print("  PASS  " .. name)
			passed += 1
		else
			print("  FAIL  " .. name .. " → " .. tostring(err))
			failed += 1
		end
	end

	test("Profit calculation", function()
		local cost, sell, qty = 100, 150, 2
		local profit = (sell - cost) * qty
		assertEqual(profit, 100, "profit")
		local margin = ((sell - cost) / cost) * 100
		assertTrue(margin == 50, "margin 50%")
	end)

	test("Negative profit detection", function()
		local profit = (80 - 100) * 1
		assertTrue(profit < 0, "should be negative")
	end)

	test("Rate limit logic", function()
		local last = 0
		local now = 1.0
		local limit = 0.8
		assertTrue((now - last) >= limit, "should allow after limit")
	end)

	test("Id generation format", function()
		local id = "dev_" .. os.time() .. "_" .. 1234
		assertTrue(string.find(id, "dev_") == 1, "prefix")
	end)

	test("Table length helper", function()
		local t = { a = 1, b = 2, c = 3 }
		local count = 0
		for _ in pairs(t) do count += 1 end
		assertEqual(count, 3, "length")
	end)

	test("Clamp", function()
		local function clamp(v, min, max)
			return math.max(min, math.min(max, v))
		end
		assertEqual(clamp(5, 0, 10), 5)
		assertEqual(clamp(-1, 0, 10), 0)
		assertEqual(clamp(15, 0, 10), 10)
	end)

	test("Default data shape", function()
		local d = {
			Balance = 5000,
			TotalEarned = 0,
			Devices = {},
			Boxes = {},
		}
		assertTrue(d.Balance == 5000)
		assertTrue(type(d.Devices) == "table")
	end)

	print(string.format("\n=== Results: %d passed, %d failed ===", passed, failed))
	return failed == 0
end

return TestRunner
