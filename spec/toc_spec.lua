describe("TOC", function()
  it("jede gelistete Datei existiert und kompiliert", function()
    local count = 0
    for line in io.lines("SquirrelSquadToolbox/SquirrelSquadToolbox.toc") do
      line = line:gsub("\r", "")
      if line ~= "" and not line:find("^#") then
        assert(loadfile("SquirrelSquadToolbox/" .. line:gsub("\\", "/")))
        count = count + 1
      end
    end
    assert.are.equal(5, count)
  end)
end)
