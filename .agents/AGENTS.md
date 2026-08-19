# Custom Agent Rules

## IBM i Subfile Fold/Drop Programmatic Control
When implementing Subfile Fold/Drop functionality in an RPG/DSPF program, if you need to update UI elements (like footer text) simultaneously when the user toggles the Fold/Drop state, you **cannot** rely on the standard `SFLDROP(CFxx)` native handling. If you do, the 5250 datastream will handle the keystroke entirely locally and swallow the input, preventing your RPG program from executing.

To force control to return to the RPG program on every toggle press:
1. **DSPF - Dummy Toggle Key**: Map the `SFLDROP` and `SFLFOLD` keywords to a dummy, unused command key (e.g., `CF11`) to satisfy the DDS compiler's requirement for a parameter.
   ```dspf
   A  49                                  SFLDROP(CF11)
   A N49                                  SFLFOLD(CF11)
   ```
2. **DSPF - Real Command Key**: Define the actual user toggle key (e.g., `F9`) as a standard command key at the file level.
   ```dspf
   A                                      CF09(09 'Fold/Drop')
   ```
3. **RPG - Manual Toggling**: In your RPG program loop, explicitly check for the response indicator (`*IN09`), manually toggle your state indicator (`*IN49`), update your UI elements/footer, and issue the `EXFMT`. The OS will respect the flipped `*IN49` state and perfectly sync the subfile display with your UI text changes.
