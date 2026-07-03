local hl_mod = require("pretty-fold.highlight")

describe("pretty-fold.highlight", function()
	describe("remap_chunks", function()
		it("should not split multibyte characters on highlight boundaries", function()
			-- Expose remap_chunks via hl_mod._remap_chunks for testing
			assert.is_function(hl_mod._remap_chunks)

			local text = "·a" -- '·' is U+00B7 (bytes \194\183), 'a' is U+0061 (byte \103)
			local raw_chunks = {
				{ " ", "FallbackGroup" }, -- byte 1: FallbackGroup
				{ "    ", "CommentGroup" }, -- bytes 2-5: CommentGroup
			}
			local fallback = "PrettyFoldContent"

			local chunks = hl_mod._remap_chunks(text, raw_chunks, fallback)

			-- If it split on byte boundaries, we would get:
			-- { { "\194", "FallbackGroup" }, { "\183", "CommentGroup" }, { "a", "CommentGroup" } }
			-- With character-boundary alignment, we must get:
			-- { { "·", "FallbackGroup" }, { "a", "CommentGroup" } }
			assert.are.same({
				{ "·", "FallbackGroup" },
				{ "a", "CommentGroup" },
			}, chunks)
		end)

		it("should handle multi-byte fill_char correctly", function()
			local text = "••a" -- '•' is U+2022 (bytes \226\128\162)
			local raw_chunks = {
				{ "  ", "Group1" }, -- bytes 1-2: Group1
				{ "   ", "Group2" }, -- bytes 3-5: Group2
			}
			local fallback = "PrettyFoldContent"

			local chunks = hl_mod._remap_chunks(text, raw_chunks, fallback)

			-- First '•' starts at byte 1 -> Group1
			-- Second '•' starts at byte 4 -> Group2 (since raw index is 4)
			-- 'a' starts at byte 7 -> Group2 (clamped to 5)
			-- Both second '•' and 'a' should be merged since they both have Group2
			assert.are.same({
				{ "•", "Group1" },
				{ "•a", "Group2" },
			}, chunks)
		end)
	end)
end)
