---
name: rtl-coding
description: Write, edit, or review ASIC RTL using Evan's SystemVerilog naming, layout, and coding conventions. Use for RTL design files and RTL starter templates.
---

# RTL coding guidelines

Use these conventions for ASIC-synthesizable RTL. Keep architectural choices and design-specific constraints with the design. Apply the rules to the requested work; adopting this skill does not require rewriting unrelated RTL.

## Starter templates

Start a new module from the appropriate template, then replace the placeholder names and header text.

- [Without parameters](templates/design_no_param.v) — modules without a parameter port list.
- [With parameters](templates/design_w_param.v) — modules with a parameter port list.

## Examples

- [SRAM macro, 1RW with lane write mask](examples/sram_macro_1rw_clkp1_rsync1_hold_wmask.v) — parameterized module: parameter port list with auto-compute, aligned port groups, resetless memory array, `always_ff` storage.
- [SRAM macro, 1R1W with lane write mask](examples/sram_macro_1r1w_clkp1_rsync1_hold_wmask.v) — independent read and write ports with a separately declared collision signal driven by a continuous assignment.

Examples show the conventions applied. Where an example differs from the rules above, the rules win. Do not carry design-specific behavior from an example into other designs.

## Language and files

- Use `.v` files with ASIC-synthesizable SystemVerilog-2017 or newer. Configure tools to parse the selected language.
- Use one module per file. Place `module` and `endmodule` at column zero.
- Begin each RTL file with a block comment containing the module name, a one-line SUMMARY, and a DESCRIPTION of the design's behavior and relevant details. Use the format below.
- Keep shared coding guidelines in this skill; keep RTL comments specific to the design.

```systemverilog
/*  design_name
    ********************************************************************************
    SUMMARY
    *******
      one_line_quick_description_of_design
    ********************************************************************************
    DESCRIPTION
    ***********
      - DETAILED_INFO
    ******************************************************************************** */
```

## Source dependencies

- Supply module and package source files through the project filelist.
- Use `` `include `` for required header contents, such as macro definitions; keep these includes in the RTL.
- Remove temporary IDE-only includes of source files before running EDA simulation, lint, or synthesis.

## Naming

| Subject | Convention |
|---|---|
| Instances | `u_` |
| Inputs / outputs / configuration | `i_` / `o_` / `cfg_` |
| Clocks | `clk`; `clk_<domain>` for multiple domains |
| Resets, normally active low | `rst`; `rst_<domain>` for multiple domains |
| Mixed reset polarities | `rst_n_<domain>` for active low; `rst_p_<domain>` for active high |
| Bit width / upper bit index | `B_` / `M_`, with `M_* = B_* - 1` |
| Element count / upper element index | `N_` / `E_`, with `E_* = N_* - 1` |
| Data type | `T_` |
| Least / most significant bit position | `L_` / `H_` |
| Bit position | `P_` |

Reset polarity and reset synchrony are separate properties.

## Declarations, constants, and selections

- Use `logic` for ordinary single-driver RTL. Use `wire` where net behavior is required, such as bidirectional connections or resolved multiple drivers.
- Separate ordinary signal declarations from assignments. Neither `logic x = expr` nor `wire x = expr` belongs in this style; use a separate `assign` or procedural assignment.
- Use named declaration bounds consistently, including single uses: `[M_DATA:0]` rather than `[B_DATA-1:0]`.
- Allow indexing and selection expressions when needed.
- Leave ordinary dimension `parameter` and `localparam` declarations untyped. Specify width and signedness when arithmetic or bit-pattern correctness depends on them.
- Put derived constants needed by ports in the parameter port list as `localparam`, under the auto-compute section.
- Use parameter values and expressions that produce legal, ASIC-synthesizable RTL. Document design-specific limits where needed. There is no general power-of-two restriction or added guard requirement.

## Logic and storage

| Purpose | Construct |
|---|---|
| Simple combinational equation | Separate `assign` |
| Procedural combinational logic | `always_comb` |
| Flip-flop state | `always_ff` |
| Intentional transparent storage | `always_latch` |

Use these intent-specific constructs instead of plain `always`.

For intentional latches, use one driver and nonblocking assignments. Document the transparent gate level and initialization behavior, and ensure the timing and mapping flow supports the intended latch. This guide does not mandate added assertions or checking machinery.

## Reset behavior

- Default to asynchronous reset assertion, with deassertion synchronized to each receiving clock domain.
- Use synchronous reset when there is a rationale.
- Allow resetless state when unwritten contents cannot affect control or valid results.
- Invalid data buses may contain X under that same condition.

## Connections and arrays

- Use explicit named port connections, such as `.clk(clk)` and `.rst(rst)`.
- Write intentionally unused outputs explicitly as `.port()`.
- Use packed arrays for grouped buses and unpacked arrays for stored elements, with descending declaration bounds.

```systemverilog
logic [E_A:0][M_W:0] bus ;

logic [M_W:0] mem [E_A:0] ;
```

## Layout and comments

- Organize code into sections; add subsections when useful.
- Put no blank line between sections. Blank lines may separate groups within a section.
- Align corresponding tokens within each group, including declaration fields, assignments, operators, and terminators. Nested blocks align independently.
- Section contents align with the star separator, four spaces beyond the opening `/*`. Optional comment details sit two spaces further inward.
- Use the section-comment forms shown below.

```systemverilog
/*  auto-compute
    ************************* */
    localparam M_SRAM_DATA  = B_SRAM_DATA  - 1 ;
    localparam E_SRAM_DEPTH = N_SRAM_DEPTH - 1 ;
```

Inside the parameter port list, use commas between declarations instead of these body-declaration semicolons.

Optional details:

```systemverilog
/*  auto-compute
    *************************
      explanatory_details
    ************************* */
```

## Project adoption

To adopt this skill in a project, add the following line to its README. Replace `PUBLIC_SKILL_URL` with the direct public URL of this SKILL.md.

```markdown
For RTL work, read and follow [rtl-coding](PUBLIC_SKILL_URL).
```

The same line can route agents from the project's AGENTS.md. Add project pointers only when requested; using this skill does not itself authorize inserting them. A moving branch link follows updates; a commit-pinned link preserves a chosen revision.
