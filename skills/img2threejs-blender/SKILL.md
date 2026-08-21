---
name: img2threejs-blender
description: Reconstruct an object, character, prop, building, or stylized subject from one or more 2D reference images as a quality-gated, animation-ready Blender 5.2 LTS model. Uses the img2threejs staged reconstruction workflow, but emits bpy geometry, materials, hierarchy, rigging helpers, colliders, cameras, and optional GLB/glTF/Three.js export.
license: Apache-2.0
version: 0.1.0
---

# img2threejs-blender

Use this skill when the user provides or points to one or more 2D images and wants a 3D reconstruction in Blender.

This is a Blender adapter for the repository's `img2threejs` reconstruction methodology. Keep the upstream discipline: analyze first, specify second, build pass-by-pass, render, compare, correct. Do not jump directly from a reference image to an unreviewed final mesh.

## Target runtime

- Blender **5.2.0 LTS**
- Python via Blender `bpy`
- Primary scene output: `.blend`
- Optional exports: `.glb`, `.gltf`, `.fbx`, `.obj`, `.stl`
- Optional web hand-off: Three.js/glTF

Never use Blender APIs known to be removed or deprecated for the 5.2 LTS target when a current equivalent exists.

## Core promise

Given a 2D reference, reconstruct the visible subject as a structured Blender scene with:

- explicit component hierarchy;
- editable procedural or authored geometry;
- physically plausible materials;
- camera matched to the reference when fidelity matters;
- pivots/origins placed for animation;
- optional armature for articulated characters or mechanisms;
- sockets/empties for attachments;
- optional collision proxies;
- clean naming and collections;
- render evidence for each accepted build pass.

A single image never reveals hidden geometry exactly. Mark unseen regions as inferred and lower confidence instead of inventing certainty.

## Upstream pipeline dependency

The repository root contains the canonical `img2threejs` scripts, grimoire, schemas, state machine, and review logic. Reuse those concepts and deterministic gates where applicable.

Resolve the repository root as the directory two levels above this skill folder.

Useful upstream stages:

- `forge/stage1_intake/*` — image probing, detail inventory, landmarks, camera evidence;
- `forge/stage2_spec/*` — assessment and sculpt specification;
- `forge/stage3_build/*` — locked build passes;
- `forge/stage4_review/*` — comparison sheets and review history;
- `grimoire/*` — rubrics for intake, geometry, materials, characters, review, self-correction.

The upstream generator emits Three.js. For this skill, translate the same spec into Blender operations rather than calling the Three.js factory generator as the final authority.

## Mandatory workflow

### 1. Inspect the reference visually

Before writing Blender code, identify:

- subject class: `object`, `character`, `architecture`, `environment`, or `hybrid`;
- silhouette and bounding proportions;
- primary axes and major planes;
- macro components;
- medium components;
- identity-defining micro details;
- attachment relationships;
- likely materials in PBR terms;
- visible deformation/articulation points;
- what the image does not show;
- camera perspective and probable focal length class.

Observation first, inference second.

### 2. Build a detail inventory

Every visible identity-defining detail must map to one of:

- geometry;
- modifier;
- curve;
- material region;
- normal/bump/displacement detail;
- decal/projected texture;
- rig/animation control;
- explicit approximation note.

Do not let a convincing texture substitute for geometry when silhouette, shadow, parallax, articulation, or attachment depends on real form.

### 3. Author a Blender reconstruction spec

Create or maintain a machine-readable spec, preferably JSON, containing at minimum:

- scene units and global scale;
- component tree;
- dimensions/proportions;
- transforms;
- parent-child relationships;
- geometry strategy per component;
- bevel/rounding strategy;
- material assignments;
- texture/projection strategy;
- origin/pivot placement;
- sockets/empties;
- collider strategy;
- rig strategy if needed;
- reference camera;
- confidence per region;
- approximation notes;
- build-pass state;
- review history.

Use upstream `ObjectSculptSpec` ideas rather than free-form prose when possible.

### 4. Build in locked passes

Do not skip ahead. Use this order:

1. `blockout`
2. `structural-pass`
3. `form-refinement`
4. `material-pass`
5. `surface-pass`
6. `lighting-pass`
7. `interaction-pass`
8. `optimization-pass`

Only modify the scope of the active pass unless a discovered earlier mistake requires `refine-spec`.

### 5. Render and compare every meaningful pass

For fidelity tasks:

- render from the matched reference camera;
- preserve reference framing;
- package reference and render side-by-side;
- inspect silhouette, proportions, part placement, material regions, and small identity details;
- fail the pass if a key feature is wrong even when the overall image looks plausible.

Decisions are exactly one of:

- `continue`
- `refine-spec`
- `refine-code`
- `request-input`
- `stop`

Do not claim success only because the scene renders.

## Blender implementation rules

### Scene organization

Use predictable collections:

```text
REF
MODEL
RIG
COLLISION
LIGHTS
CAMERAS
EXPORT
DEBUG
```

Use stable names such as:

```text
OBJ_<component>
MAT_<material>
RIG_<subject>
CTRL_<control>
SOCKET_<name>
COL_<component>
CAM_REF
```

### Geometry strategy

Choose the cheapest editable representation that preserves visible form:

- boxes/cylinders/spheres for early blockout;
- curves for cables, pipes, trims, rails, stems;
- bevelled profile meshes for hard-surface edges;
- mirror/array for repeated symmetric parts;
- Geometry Nodes for scalable repetition or procedural assemblies;
- continuous custom mesh where a region's silhouette cannot be represented by disconnected primitives;
- shrinkwrap/projected geometry for image-constrained panels or decals;
- sculpting/remesh only when procedural hard-surface construction is structurally inadequate.

Avoid primitive soup in the final form pass.

### Hard-surface defaults

Prefer:

- real bevels where silhouette/highlights require them;
- weighted normals or appropriate smooth-by-angle workflow when beneficial;
- non-destructive modifiers while iteration is active;
- applied transforms before export when required;
- manifold geometry for fabrication/export tasks.

### Architecture defaults

For buildings and interiors:

- establish real-world scale early;
- infer a consistent module/grid from visible dimensions;
- separate structural shell, openings, trim, roof, glazing, fixtures, furniture, and site elements;
- use arrays/instances for repeated windows, mullions, cladding, balusters, tiles, or facade modules;
- do not bake repeated architecture into one opaque mesh unless optimization requires it at the final pass.

### Character defaults

For characters:

- derive head-unit proportions and visible landmarks;
- use continuous anatomy volumes for head, torso, and limbs where needed;
- place facial landmarks before small detail work;
- distinguish geometric likeness from texture likeness;
- use armature-compatible topology when animation is requested;
- create bones/controls only after proportions are accepted;
- keep clothing/accessories attached to the correct body regions;
- do not fake a face using disconnected floating primitives if the target requires a continuous head surface.

### Materials

Use Principled BSDF as the default PBR basis unless a different shader is justified.

For each material region, reason separately about:

- base color;
- metallic;
- roughness;
- normal/bump;
- transmission;
- coat;
- alpha;
- emission;
- displacement.

Do not reuse color texture data blindly as roughness/metalness.

When maximum reference fidelity matters, reference projection is allowed for visible surfaces after camera matching and approximate de-lighting. Label projected regions clearly and do not imply hidden-side fidelity.

### Camera matching

For a single reference image:

1. estimate perspective class;
2. set image dimensions/aspect ratio;
3. tune focal length and camera distance together;
4. align major vanishing directions;
5. match subject occupancy in frame;
6. only then judge geometric fidelity.

Do not deform geometry to compensate for a wrong camera.

### Rigging and interaction

When animation or game use is requested:

- place object origins intentionally;
- create empties as sockets;
- use armatures for articulated organic/mechanical chains when appropriate;
- separate rigid movable parts from deforming parts;
- create low-complexity collision proxies in `COLLISION`;
- expose key controls through custom properties only when useful;
- preserve hierarchy in GLB export.

### Lighting

Reference matching and presentation lighting are different tasks.

For review, match the reference enough to compare form and materials.
For final presentation, create a deliberate lighting setup without hiding geometric mistakes in darkness, bloom, fog, or extreme depth of field.

## Blender script contract

When generating `bpy` code:

- make scripts idempotent where practical;
- isolate scene cleanup to known generated collections rather than deleting arbitrary user content;
- create helper functions for objects, materials, collections, transforms, and naming;
- store major dimensional constants in one parameter block;
- avoid hard-coded magic transforms scattered across the file;
- add comments only where intent is not obvious;
- preserve user data outside the generated reconstruction scope;
- save intermediate `.blend` files at meaningful milestones when the execution environment permits it.

Preferred high-level structure:

```python
PARAMS = {...}

def ensure_collections(): ...
def build_materials(): ...
def build_blockout(): ...
def build_structure(): ...
def refine_forms(): ...
def add_surfaces(): ...
def build_rig_and_sockets(): ...
def build_collision(): ...
def setup_reference_camera(): ...
def setup_review_lighting(): ...
def export_if_requested(): ...
def main(): ...
```

## Multi-view references

When two or more coherent views are available:

- solve scale and camera per view;
- identify shared landmarks/components;
- reconcile conflicting silhouette evidence;
- prefer geometry that satisfies all views;
- use visual-hull-like reasoning for opaque silhouettes when helpful;
- mark still-unseen areas as inferred.

Never independently model each view into mutually inconsistent geometry.

## Output modes

Choose the lowest-cost mode that satisfies the request:

### A. Blender procedural reconstruction
Best default for editable models.

Deliver `bpy` generation/edit code plus `.blend` when executable access exists.

### B. Blender + GLB
Use for game engines, web, or interchange.

Keep hierarchy, pivots, materials, and animation export-safe.

### C. Blender + Three.js
Use when the same subject also needs a web procedural version.

Treat Blender and Three.js as two backends driven by the same reconstruction spec rather than manually rebuilding twice.

### D. Hero fidelity
Use camera matching, higher geometric density, projection where justified, and stricter per-region review.

### E. Low-poly/game-ready
Protect silhouette and identity first, then optimize topology, materials, draw calls, and texture footprint.

## Acceptance criteria

A reconstruction is not finished until:

- silhouette is credible from the intended view(s);
- major proportions are correct;
- visible component relationships are correct;
- identity-defining details are represented or explicitly marked approximate;
- materials read correctly under neutral review lighting;
- no visible parts float unintentionally;
- pivots/origins are usable;
- requested rigging/interaction works;
- export passes validation if export was requested;
- review notes state what remains inferred from unseen regions.

## Reporting rule

After each meaningful pass, report:

- what changed;
- which dimensions/parameters changed;
- what improved;
- what still does not match;
- why the next action is `continue`, `refine-spec`, or `refine-code`.

Never call an approximation exact.
