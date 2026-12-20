local _, NS = ...

-- core/StepperSetup.lua — wires the addon into LibKa0s-Stepper-1.0 (performance-§13/§14,
-- library-stack-§7; adopted by PL-R-PanelMaster, Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS).
--
-- ── WHAT IS ADOPTED ─────────────────────────────────────────────────────────────
--
-- `New`, through NS.NewStepper(descriptor), for work this addon spreads over frames so no frame it
-- causes passes the owner's budgets: the Panels page's first fill (settings/PanelEditor.lua, the
-- editor a frame after the band) and the canvas repaint of many panels (modules/Canvas.lua). Every
-- stepper gets the addon's stand-down latch as its `lifecycle` (no step while stood down) and the
-- gated console as its `debug` sink (one TIMING line a run, one a step over twice its budget).
-- The idle queue (`WhenIdle`) is not called here: the library's settings descriptor fields
-- (`fontPreload`, `skinPickerWarm`) use it on this addon's behalf.
--
-- ── WITH NO LIBRARY ─────────────────────────────────────────────────────────────
--
-- NS.NewStepper answers nil, and every caller does its work at once, in the caller's frame, as it did
-- before the adoption. So does a client with no `C_Timer.NewTimer`, where a stepper's Start answers
-- false (the headless suite's mock is one).
--
-- ── POSITION ────────────────────────────────────────────────────────────────────
--
-- Conventional: it needs only LibStub at load, and reads NS.Lifecycle and NS.Debug at call time.

local lib = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
NS.StepperLib = lib

--- A LibKa0s-Stepper-1.0 stepper for `descriptor` (its `name` and `step` required, the library's
--- other fields optional), with the addon's latch and debug sink filled in when the descriptor leaves
--- them out. nil without the library.
function NS.NewStepper(descriptor)
  if not (lib and lib.New) then return nil end
  if descriptor.lifecycle == nil then descriptor.lifecycle = NS.Lifecycle end
  if descriptor.debug == nil then
    descriptor.debug = function(tag, message)
      if NS.Debug then NS.Debug(tag, "%s", message) end
    end
  end
  return lib:New(descriptor)
end
