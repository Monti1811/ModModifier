---------------------------------------------Colours----------------------------------------------

local modifier_colours = {
    {112/ 255, 128/ 255, 144/ 255,1},	-- SlateGray 1
    {210/ 255, 105/ 255, 30/ 255,1},	-- Chocolate 2
    {255/ 255, 255/ 255, 255/ 255,1},	-- White 3
    {0/ 255, 100/ 255, 0/ 255,1}, 		-- DarkGreen 4
    {0/ 255, 191/ 255, 255/ 255,1}, 	-- DeepSkyBlue 5
    {255/ 255, 0/ 255, 255/ 255,1}, 	-- Fuchsia 6
    {255/ 255, 215/ 255, 0/ 255,1}, 	-- Gold 7
    {128/ 255, 128/ 255, 128/ 255,1}, 	-- Grey 8
    {0/ 255, 0/ 255, 0/ 255,1}, 		-- Black 9
}

local modifier_colours2 = {
    {112/ 255, 128/ 255, 144/ 255, 0.3},	-- SlateGray 1
    {210/ 255, 105/ 255, 30/ 255, 0.3},		-- Chocolate 2
    {255/ 255, 255/ 255, 255/ 255, 0.3},	-- White 3
    {0/ 255, 100/ 255, 0/ 255, 0.3}, 		-- DarkGreen 4
    {0/ 255, 191/ 255, 255/ 255, 0.3}, 		-- DeepSkyBlue 5
    {255/ 255, 0/ 255, 255/ 255, 0.3}, 		-- Fuchsia 6
    {255/ 255, 215/ 255, 0/ 255, 0.3}, 		-- Gold 7
    {128/ 255, 128/ 255, 128/ 255, 0.3}, 	-- Grey 8
    {0/ 255, 0/ 255, 0/ 255, 0.3}, 			-- Black 9
}

function mixcolours(table1,table2,...)
    if table1 == nil then
        return {1,1,1,1}
    end
    if not table2 then
        return table1
    end
    local table3 = {}
    for k,v in ipairs(table1) do
        table.insert(table3, math.min((table1[k]+table2[k])/2,1))
    end
    return mixcolours(table3,...)
end

function GiveColourTable(num,...)
    if num == nil then
        return
    else
        return modifier_colours[num:value()],GiveColourTable(...)
    end
end

colour_table_rainbow = {}

for count = 0,255,8 do
    table.insert(colour_table_rainbow,{ 255 / 255, count / 255, 0 / 255, 1 })
end
for count = 0,255,8 do
    table.insert(colour_table_rainbow,{ 255 - count / 255, 255 / 255, 0 / 255, 1 })
end
for count = 0,255,8 do
    table.insert(colour_table_rainbow,{ 0 / 255, 255 / 255, count / 255, 1 })
end
for count = 0,255,8 do
    table.insert(colour_table_rainbow,{ 0 / 255, 255 - count / 255, 255 / 255, 1 })
end
for count = 0,255,8 do
    table.insert(colour_table_rainbow,{ count / 255, 0 / 255, 255 / 255, 1 })
end
for count = 0,255,8 do
    table.insert(colour_table_rainbow,{ 255 / 255, 0 / 255, 255 - count/ 255, 1 })
end

function rainbowcolor(self,step)
    step = step or 1
    local colour = colour_table_rainbow[self.colourtablepos]
    if self.colourtablepos >= #colour_table_rainbow then
        self.colourtablepos = 1
    end
    self.colourtablepos = self.colourtablepos + step
    return colour
end