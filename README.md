# NavBrain

NavBrain is an open-source, Godot 4-based auditory and visual stimulation application. It is designed to act as a "navigation system for the brain," inducing altered states of consciousness, deep relaxation, and focus through carefully timed sensory sequences. 

The application utilizes dynamic shader-based optical flows (like Vection Tunnels and Peripheral Drifts) paired with precisely generated audio frequencies (Binaural Beats, Isochronic Tones, and Pink Noise).

## Core Features
1. **Visual Entrainment**: Uses programmable WebGL/Godot shaders to render optical illusions.
   - *Vection Tunnel*: Induces illusory self-motion.
   - *Motion Aftereffect*: Recalibrates visual perception.
   - *Peripheral Drift*: Soft attentional shifting.
   - *Binocular Rivalry*: Induces deep focus and alternate cognitive states.
2. **Audio Entrainment**: Dynamic GDScript-generated audio tracks.
   - *Binaural Beats*: Dual-channel phase offsets targeting Theta, Alpha, and Gamma bands.
   - *Isochronic Tones*: Rhythmic pulsing for hard-sync brainwave entrainment.
   - *Pink Noise/Brown Noise*: Ambient masking and sensory settling.
3. **Session Framework**: Sequences visual and audio behaviors using strictly timed, fade-in/fade-out "Steps" built on a custom `SessionManager`. 
4. **Adaptive UI**: Touch-friendly, minimalistic overlay built with Godot Control nodes. 

## Project Structure
- `scripts/autoload/`: Globals, AudioEngine, TimingEngine, Navigation Logging.
- `scripts/data/`: `SessionData`, `SessionStep`, `PresetSessions` (where all routines are defined).
- `scripts/effects/`: Wrappers for shader materials manipulating Visuals over time.
- `shaders/`: Raw `.gdshader` files executing mathematical visual effects on the GPU.
- `scripts/ui/`: `App.gd`, Screen interfaces, and `SessionPlayerUI.gd`.

## Getting Started
1. Install **Godot 4.5+** (Compatibility renderer heavily supported).
2. Open the Godot Project Manager, browse to this cloned repository (`project.godot`), and select Import & Edit.
3. Press **F5** (or the Play button) to run the `main.tscn` scene.
4. Select "Begin Sessions", choose a protocol like "Deep Calm", and allow the system to guide your visual and auditory state.

## Current State
`Status: Alpha`
Currently optimized for testing in desktop environments. Future updates will target optimized export templates for Android and iOS mobile platforms, creating a standalone offline application.

## Contribution & License
Completely open source. Built natively using GDScript and Godot 4 UI elements. Community pull-requests for new Shader effects, Audio patterns, or Session Presets are deeply encouraged. 
