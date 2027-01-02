# PSX tools: free tools, shaders and assets for PS1-style games

[![A 360° picture turned into a PS1-style sky](img/og.png)](https://noham677.github.io/psx-tools/)

Everything runs in your browser or is one small file. Nothing to install, no account, nothing is uploaded. Made for **Godot 4**, **Unity**, **Blender**, Unreal and Roblox.

## Tools in the browser

| | |
|---|---|
| [![PSX Texture Maker](img/og-texture.png)](https://noham677.github.io/psx-tools/texture-maker/) | [![PSX Model Maker](img/og-model.png)](https://noham677.github.io/psx-tools/model-maker/) |
| **[Texture maker](https://noham677.github.io/psx-tools/texture-maker/)**: any picture into a seamless PS1-style texture | **[Model maker](https://noham677.github.io/psx-tools/model-maker/)**: any GLB model into a low-poly PS1-style one |
| [![PSX Skybox Maker](img/og.png)](https://noham677.github.io/psx-tools/) | [![Cubemap converter](img/og-cubemap.png)](https://noham677.github.io/psx-tools/panorama-to-cubemap/) |
| **[Skybox maker](https://noham677.github.io/psx-tools/)**: any 360° panorama into a PS1-style skybox | **[Cubemap converter](https://noham677.github.io/psx-tools/panorama-to-cubemap/)**: a panorama into six faces for Unity, Godot, three.js, Unreal, and [Roblox](https://noham677.github.io/psx-tools/roblox-skybox-converter/) |
| [![PS1 Character Maker](img/og-charmaker.jpg)](https://noham677.github.io/psx-tools/ps1-character-maker/) | [![Space skybox generator](img/og-spacegen.jpg)](https://noham677.github.io/psx-tools/space-skybox-generator/) |
| **[Character maker](https://noham677.github.io/psx-tools/ps1-character-maker/)**: faces, hair and clothes into a rigged, animated GLB | **[Space skybox generator](https://noham677.github.io/psx-tools/space-skybox-generator/)**: nebulas, stars and planets, up to 8K |

There's also a **[PS1 filter](https://noham677.github.io/psx-tools/ps1-filter/)** that turns a photo into a 1997 game screenshot.

Four of them are single files that work offline: `maker.html` (skies), `texture.html` (textures), `model.html` (models), `filter.html` (photos).

## PS1 shaders and scripts

The files are in [`code/`](code). Use them in any project, free or paid, without credit.

| File | What it does | Guide |
|---|---|---|
| [`code/godot/ps1_surface.gdshader`](code/godot/ps1_surface.gdshader) | Vertex snapping and affine texture warp, Godot 4 | [PS1 look in Godot 4](https://noham677.github.io/psx-tools/godot-ps1-skybox/) |
| [`code/godot/ps1_dither.gdshader`](code/godot/ps1_dither.gdshader) | 15-bit colour and dither on the whole screen, Godot 4 | [PS1 look in Godot 4](https://noham677.github.io/psx-tools/godot-ps1-skybox/) |
| [`code/unity/LowRes.cs`](code/unity/LowRes.cs) | 240p picture without smoothing, Unity | [PS1 look in Unity](https://noham677.github.io/psx-tools/unity-ps1-skybox/) |
| [`code/godot/ps1_sky.gd`](code/godot/ps1_sky.gd) | A panorama as a sky with hard pixels, and fog that matches, Godot 4 | [PS1 look in Godot 4](https://noham677.github.io/psx-tools/godot-ps1-skybox/) |
| [`code/unity/Editor/PS1Sky.cs`](code/unity/Editor/PS1Sky.cs) | Makes a skybox material from six pictures in one click, Unity | [PS1 look in Unity](https://noham677.github.io/psx-tools/unity-ps1-skybox/) |
| [`code/unity/PS1Lit.shader`](code/unity/PS1Lit.shader) | Vertex snapping and affine texture warp for Unity, with lights, shadows and fog. One file for Built-in and URP | [PS1 shader for Unity](https://noham677.github.io/psx-tools/unity-ps1-shader/) |
| [`code/godot/npc.gd`](code/godot/npc.gd) | NPCs that wander, stop, step aside and turn to the player, Godot 4 | [NPCs that wander in Godot 4](https://noham677.github.io/psx-tools/godot-npc-wander/) |
| [`code/unity/WanderingNpc.cs`](code/unity/WanderingNpc.cs) | The same with a NavMeshAgent, Unity | [NPCs that wander in Unity](https://noham677.github.io/psx-tools/unity-npc-wander/) |
| [`code/unity/NavMeshOnStart.cs`](code/unity/NavMeshOnStart.cs) | Builds a NavMesh from the colliders when the scene starts, no package, Unity | [NPCs that wander in Unity](https://noham677.github.io/psx-tools/unity-npc-wander/) |
| [`code/unity/SkySwitcher.cs`](code/unity/SkySwitcher.cs), [`SkyFade.shader`](code/unity/SkyFade.shader) | Changes, turns and fades the skybox at runtime, Unity (Built-in and URP) | [Change the sky in Unity](https://noham677.github.io/psx-tools/unity-change-skybox/) |
| [`code/godot/flicker_light.gd`](code/godot/flicker_light.gd) | A light that flickers: a pattern of letters, or a flame, Godot 4 | [Flickering light](https://noham677.github.io/psx-tools/flickering-light/) |
| [`code/unity/FlickerLight.cs`](code/unity/FlickerLight.cs) | The same for Unity | [Flickering light](https://noham677.github.io/psx-tools/flickering-light/) |
| [`code/godot/crt.gdshader`](code/godot/crt.gdshader), [`vhs.gdshader`](code/godot/vhs.gdshader) | An old TV and a worn tape on the whole screen, Godot 4 | [CRT and VHS shaders](https://noham677.github.io/psx-tools/godot-crt-vhs-shader/) |
| [`code/animated`](code/animated) | Plays a 4 x 4 sprite sheet on a wall or a screen, Godot 4 and Unity | [Animated textures](https://noham677.github.io/psx-tools/animated-textures/) |
| [`code/day-night`](code/day-night) | Day/night cycle that fades between three skies, Godot 4 and Unity | [Day/night cycle](https://noham677.github.io/psx-tools/day-night-skybox/) |
| [`code/blender/ps1_look.py`](code/blender/ps1_look.py) | A whole scene rendered like a PS1 game: snapping, warp, dither. Blender 4.5 LTS and 5.2 LTS | [PS1 look in Blender](https://noham677.github.io/psx-tools/blender-ps1-look/) |

New to the style? [What makes a game look like PS1](https://noham677.github.io/psx-tools/ps1-look/) shows it in seven steps on one scene.

## Free downloads

All on one page, with pictures: **[free PSX assets](https://noham677.github.io/psx-tools/free-psx-assets/)**.

- **Godot 4:** an [endless Backrooms generator](https://noham677.github.io/psx-tools/godot-backrooms/) you can walk in, a [first-person horror starter project](https://noham677.github.io/psx-tools/godot-ps1-starter/), a [fixed camera project with tank controls](https://noham677.github.io/psx-tools/godot-fixed-cameras/) and a [day/night sky add-on](https://noham677.github.io/psx-tools/godot-day-night-sky/)
- **Unity:** an [endless Backrooms generator](https://noham677.github.io/psx-tools/unity-backrooms/) in one C# script, a [horror starter package](https://noham677.github.io/psx-tools/unity-ps1-starter/) with a player, a flashlight and 20 props, and a [fixed camera project with tank controls](https://noham677.github.io/psx-tools/unity-fixed-cameras/), Built-in and URP
- **Blender:** an [asset library](https://noham677.github.io/psx-tools/blender-psx-assets/) with 20 models, 12 materials and 12 skies to drag from the Asset Browser
- **People:** [8 animated people](https://noham677.github.io/psx-tools/godot-npc-wander/) who walk around by themselves, and [a student with a flashlight](https://noham677.github.io/psx-tools/free-ps1-character/)
- **3D models:** a [rigged monster with 7 animations](https://noham677.github.io/psx-tools/free-psx-monster/) and [10 props](https://noham677.github.io/psx-tools/free-psx-props/) and [dead trees](https://noham677.github.io/psx-tools/free-psx-trees/) (GLB, FBX)
- **Textures:** [12 horror textures](https://noham677.github.io/psx-tools/free-psx-horror-textures/), [Backrooms walls, carpet and ceiling](https://noham677.github.io/psx-tools/free-backrooms-textures/) and a [sci-fi corridor](https://noham677.github.io/psx-tools/free-psx-scifi-textures/)
- **Skies:** [11 PS1-style skyboxes](https://noham677.github.io/psx-tools/free-psx-skyboxes/), a [graveyard](https://noham677.github.io/psx-tools/free-horror-skybox/), a [neon city](https://noham677.github.io/psx-tools/free-cyberpunk-skybox/), an [anime sky](https://noham677.github.io/psx-tools/free-anime-skybox/) and [16 Roblox skies](https://noham677.github.io/psx-tools/free-roblox-skyboxes/)
- **Sounds and font:** [8 horror sounds](https://noham677.github.io/psx-tools/free-horror-sounds/) and a [pixel font](https://noham677.github.io/psx-tools/free-ps1-font/) in three styles

Each page has its own licence lines. In short: use them in your games, free or paid, but don't sell or share the files on their own.

## Two free games made with these assets

[![Six Cameras](img/og-six-cameras.jpg)](https://noham677.github.io/psx-tools/six-cameras/)

[Six Cameras](https://noham677.github.io/psx-tools/six-cameras/), a security-camera horror game, and [Haunted Dollhouse Sort](https://noham677.github.io/psx-tools/haunted-dollhouse-sort/), a spooky sorting game. Both play in the browser.

---

Found a bug, or missing a format? [Open an issue](https://github.com/Noham677/psx-tools/issues). More packs: [noham677.itch.io](https://noham677.itch.io)
