# Runtime

main.tscn instantiates game.gd. A CanvasLayer holds the current screen. Each transition removes old controls immediately and queues disposal. stage.gd builds shared materials, primitive meshes, collision rectangles, cameras and actor rigs. skyline.gd draws the title illustration. score.gd synthesizes PCM notes and cycles through twelve voices.

story.gd defines choice tuples of label, reply, trust, affection and fear. Memory keys are idempotent within one life. game.gd routes wedding, room, door, fight, choice, call, end and roof phases. Room input is suspended during dialogue. Combat restarts at full resolve on reload.

archive.gd writes version 2 JSON in user://life1 through life3, verifies a temporary file, rotates a valid primary into .bak, then renames. Load order is primary, temporary, backup. Settings use options.cfg. No remote storage. Validation checks profiles, phase, positions, history entries and flags. On every read story.gd derives contact stats from the event ledger, including schema 1 files. A read alone does not rewrite a slot. Only Elian’s trust can activate Soul Bond.

The steps state handles button or arrow input. Stage animation tweens run independently of the untimed dance state. The existing save schema carries guest, dance and call outcomes as optional flags. garden.gd derives the arrangement and petal colours from history without storing render state. build-mobile.sh regenerates developer packages. Keep build/.gdignore in place to prevent importing generated Xcode assets.

investigation.gd stores clue mappings and the note order. The notebook derives progress from interaction flags. rooftop.gd extends the apartment stage and shares the movement controller. The roof phase persists position, time layer, witness and phone choices. Geometry and collision remain aligned between the two layers. The third payphone choice requires the exchange event.
