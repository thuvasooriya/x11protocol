# x11-protocol-zig specification

comprehensive technical specification for the x11 protocol implementation

## overview

x11-protocol-zig provides complete, type-safe bindings for the x11 wire protocol. the library implements the full core protocol plus essential extensions with zero heap allocation and compile-time safety guarantees.

**design principles:**
1. low-level direct mapping to x11 wire protocol
2. zero-cost abstractions with no runtime overhead
3. compile-time safety through type system
4. explicit control over all protocol operations
5. extensible architecture for x11 extensions

## protocol coverage

### core protocol (100% complete)

**120 request opcodes** (opcodes 1-119, 127; 120-126 reserved)

**window management (15 requests):**
- CreateWindow, DestroyWindow, DestroySubwindows
- MapWindow, MapSubwindows, UnmapWindow, UnmapSubwindows
- ConfigureWindow, CirculateWindow, ReparentWindow
- ChangeWindowAttributes, GetWindowAttributes
- QueryTree

**property and atom operations (9 requests):**
- InternAtom, GetAtomName
- ChangeProperty, DeleteProperty, GetProperty, ListProperties
- SetSelectionOwner, GetSelectionOwner, ConvertSelection

**graphics context and drawing (26 requests):**
- CreateGC, ChangeGC, CopyGC, FreeGC
- SetDashes, SetClipRectangles
- ClearArea, CopyArea, CopyPlane
- PolyPoint, PolyLine, PolySegment, PolyRectangle, PolyArc
- FillPoly, PolyFillRectangle, PolyFillArc
- PolyText8, PolyText16, ImageText8, ImageText16
- PutImage, GetImage

**input and event handling (18 requests):**
- GrabPointer, UngrabPointer, GrabButton, UngrabButton
- GrabKeyboard, UngrabKeyboard, GrabKey, UngrabKey
- GrabServer, UngrabServer, AllowEvents
- ChangeActivePointerGrab
- SetInputFocus, GetInputFocus
- QueryPointer, GetMotionEvents, TranslateCoordinates
- WarpPointer, QueryKeymap, SendEvent

**font operations (7 requests):**
- OpenFont, CloseFont, QueryFont, QueryTextExtents
- ListFonts, ListFontsWithInfo
- SetFontPath, GetFontPath

**pixmap operations (2 requests):**
- CreatePixmap, FreePixmap

**colormap operations (14 requests):**
- CreateColormap, FreeColormap, CopyColormapAndFree
- InstallColormap, UninstallColormap, ListInstalledColormaps
- AllocColor, AllocNamedColor, AllocColorCells, AllocColorPlanes
- FreeColors, StoreColors, StoreNamedColor
- QueryColors, LookupColor

**cursor operations (4 requests):**
- CreateCursor, CreateGlyphCursor, FreeCursor, RecolorCursor
- QueryBestSize

**keyboard and pointer control (12 requests):**
- ChangeKeyboardMapping, GetKeyboardMapping
- ChangeKeyboardControl, GetKeyboardControl
- ChangePointerControl, GetPointerControl
- SetPointerMapping, GetPointerMapping
- SetModifierMapping, GetModifierMapping
- Bell

**screen saver (3 requests):**
- SetScreenSaver, GetScreenSaver, ForceScreenSaver

**access control (4 requests):**
- ChangeHosts, ListHosts
- SetAccessControl, SetCloseDownMode

**extension system (2 requests):**
- QueryExtension, ListExtensions

**miscellaneous (4 requests):**
- RotateProperties
- KillClient, NoOperation

### reply structures

**64 reply types** covering all requests that return data:

- GetGeometry, GetWindowAttributes, QueryTree
- InternAtom, GetAtomName, GetProperty, ListProperties
- GetSelectionOwner
- QueryPointer, GetMotionEvents, TranslateCoordinates
- GetInputFocus, QueryKeymap
- GrabPointer, GrabKeyboard
- QueryFont, QueryTextExtents, ListFonts, ListFontsWithInfo, GetFontPath
- GetImage
- ListInstalledColormaps
- AllocColor, AllocNamedColor, AllocColorCells, AllocColorPlanes
- QueryColors, LookupColor
- QueryBestSize
- QueryExtension, ListExtensions
- GetKeyboardMapping, GetKeyboardControl
- GetPointerControl, GetScreenSaver
- ListHosts
- GetPointerMapping, SetPointerMapping
- GetModifierMapping, SetModifierMapping

**reply structure guarantees:**
- all replies are exactly 32 bytes on wire
- 8-byte header (code, unused, sequence, length)
- 24-byte data section (varies by reply type)
- compile-time size assertions enforce correctness

### event structures

**35 event types** (events 2-34, full coverage):

**keyboard events:**
- KeyPress (2), KeyRelease (3)
- KeymapNotify (11)

**pointer events:**
- ButtonPress (4), ButtonRelease (5)
- MotionNotify (6)
- EnterNotify (7), LeaveNotify (8)

**window events:**
- CreateNotify (16), DestroyNotify (17)
- MapNotify (19), UnmapNotify (18), MapRequest (20)
- ReparentNotify (21)
- ConfigureNotify (22), ConfigureRequest (23)
- GravityNotify (24)
- CirculateNotify (26), CirculateRequest (27)
- ResizeRequest (25)

**visibility events:**
- Expose (12)
- GraphicsExposure (13), NoExposure (14)
- VisibilityNotify (15)

**focus events:**
- FocusIn (9), FocusOut (10)

**property and selection events:**
- PropertyNotify (28)
- SelectionClear (29), SelectionRequest (30), SelectionNotify (31)

**colormap events:**
- ColormapNotify (32)

**client communication:**
- ClientMessage (33)

**input device events:**
- MappingNotify (34)

**event structure guarantees:**
- all events are exactly 32 bytes on wire
- byte 0 contains event code
- sequence number in bytes 2-3
- compile-time size assertions enforce correctness

### error codes

**17 error types:**
- Request (1), Value (2), Window (3), Pixmap (4), Atom (5)
- Cursor (6), Font (7), Match (8), Drawable (9), Access (10)
- Alloc (11), Colormap (12), GContext (13), IDChoice (14)
- Name (15), Length (16), Implementation (17)

**error structure:**
- 32 bytes total (matches reply size)
- contains error code, sequence number, resource id
- detailed error information preserved

## type system

### enumerations (30+ types)

**window types:**
- WindowClass (InputOutput, InputOnly, CopyFromParent)
- BackingStore (NotUseful, WhenMapped, Always)
- MapState (Unmapped, Unviewable, Viewable)

**geometry types:**
- StackMode (Above, Below, TopIf, BottomIf, Opposite)
- BitGravity (Forget, NorthWest, North, NorthEast, West, Center, East, SouthWest, South, SouthEast, Static)
- WinGravity (Unmap, NorthWest, North, NorthEast, West, Center, East, SouthWest, South, SouthEast, Static)

**graphics context:**
- GCFunction (Clear, And, AndReverse, Copy, AndInverted, NoOp, Xor, Or, Nor, Equiv, Invert, OrReverse, CopyInverted, OrInverted, Nand, Set)
- LineStyle (Solid, OnOffDash, DoubleDash)
- CapStyle (NotLast, Butt, Round, Projecting)
- JoinStyle (Miter, Round, Bevel)
- FillStyle (Solid, Tiled, Stippled, OpaqueStippled)
- FillRule (EvenOdd, Winding)

**visual types:**
- VisualClass (StaticGray, GrayScale, StaticColor, PseudoColor, TrueColor, DirectColor)

**image formats:**
- ImageFormat (Bitmap, XYPixmap, ZPixmap)

**input handling:**
- GrabMode (Sync, Async)
- AllowEventsMode (AsyncPointer, SyncPointer, ReplayPointer, AsyncKeyboard, SyncKeyboard, ReplayKeyboard, AsyncBoth, SyncBoth)

**coordinate modes:**
- CoordMode (Origin, Previous)

**property modes:**
- PropertyMode (Replace, Prepend, Append)

**colormap modes:**
- ColormapAlloc (None, All)

**visibility states:**
- Visibility (Unobscured, PartiallyObscured, FullyObscured)

**focus modes:**
- FocusMode (Normal, WhileGrabbed, Grab, Ungrab)
- NotifyDetail (Ancestor, Virtual, Inferior, Nonlinear, NonlinearVirtual, Pointer, PointerRoot, None)

**host modes:**
- HostMode (Insert, Delete)
- HostFamily (Internet, DECnet, Chaos, ServerInterpreted, InternetV6)

**access control:**
- AccessControl (Disable, Enable)
- CloseDownMode (Destroy, RetainPermanent, RetainTemporary)

**mapping status:**
- MappingStatus (Success, Busy, Failed)

**place modes:**
- Place (Top, Bottom)

### packed struct bitmasks

**event selection:**
```zig
EventMask = packed struct(u32) {
    key_press: bool,
    key_release: bool,
    button_press: bool,
    button_release: bool,
    enter_window: bool,
    leave_window: bool,
    pointer_motion: bool,
    pointer_motion_hint: bool,
    button1_motion: bool,
    button2_motion: bool,
    button3_motion: bool,
    button4_motion: bool,
    button5_motion: bool,
    button_motion: bool,
    keymap_state: bool,
    exposure: bool,
    visibility_change: bool,
    structure_notify: bool,
    resize_redirect: bool,
    substructure_notify: bool,
    substructure_redirect: bool,
    focus_change: bool,
    property_change: bool,
    colormap_change: bool,
    owner_grab_button: bool,
    _padding: u7 = 0,
};
```

**window attributes:**
```zig
CWMask = packed struct(u32) {
    back_pixmap: bool,
    back_pixel: bool,
    border_pixmap: bool,
    border_pixel: bool,
    bit_gravity: bool,
    win_gravity: bool,
    backing_store: bool,
    backing_planes: bool,
    backing_pixel: bool,
    override_redirect: bool,
    save_under: bool,
    event_mask: bool,
    do_not_propagate_mask: bool,
    colormap: bool,
    cursor: bool,
    _padding: u17 = 0,
};
```

**configure window:**
```zig
ConfigureWindowMask = packed struct(u16) {
    x: bool,
    y: bool,
    width: bool,
    height: bool,
    border_width: bool,
    sibling: bool,
    stack_mode: bool,
    _padding: u9 = 0,
};
```

**graphics context:**
```zig
GCMask = packed struct(u32) {
    function: bool,
    plane_mask: bool,
    foreground: bool,
    background: bool,
    line_width: bool,
    line_style: bool,
    cap_style: bool,
    join_style: bool,
    fill_style: bool,
    fill_rule: bool,
    tile: bool,
    stipple: bool,
    tile_stipple_x_origin: bool,
    tile_stipple_y_origin: bool,
    font: bool,
    subwindow_mode: bool,
    graphics_exposures: bool,
    clip_x_origin: bool,
    clip_y_origin: bool,
    clip_mask: bool,
    dash_offset: bool,
    dashes: bool,
    arc_mode: bool,
    _padding: u9 = 0,
};
```

**button mask:**
```zig
ButtonMask = packed struct(u16) {
    button1: bool,
    button2: bool,
    button3: bool,
    button4: bool,
    button5: bool,
    shift: bool,
    lock: bool,
    control: bool,
    mod1: bool,
    mod2: bool,
    mod3: bool,
    mod4: bool,
    mod5: bool,
    _padding: u3 = 0,
};
```

### geometry types

**point:**
```zig
Point = extern struct {
    x: i16,
    y: i16,
};
```

**rectangle:**
```zig
Rectangle = extern struct {
    x: i16,
    y: i16,
    width: u16,
    height: u16,
};
```

**arc:**
```zig
Arc = extern struct {
    x: i16,
    y: i16,
    width: u16,
    height: u16,
    angle1: i16,
    angle2: i16,
};
```

## extension framework

### supported extensions (8 frameworks)

**render - modern anti-aliased graphics**
- 9 request structures
- 1 reply structure
- picture-based rendering model
- alpha compositing support
- text rendering with glyphs

**randr - monitor configuration**
- 10 request structures
- 5 reply structures
- output/crtc management
- resolution and rotation control
- multi-monitor support

**xfixes - cursor and region operations**
- base types defined
- cursor hiding/showing
- region manipulation
- selection tracking

**damage - efficient screen updates**
- base types defined
- damage tracking regions
- minimal repaint support

**shape - non-rectangular windows**
- base types defined
- window shape masks
- input shape support

**composite - compositing manager support**
- base types defined
- window redirection
- manual compositing

**xinput2 - modern input devices**
- base types defined
- multi-touch support
- raw input events
- device hierarchy

**glx - opengl integration**
- base types defined
- opengl context creation
- drawable binding

### extension architecture

all extensions follow consistent pattern:
1. extension query and version negotiation
2. typed resource ids (Picture, Output, Crtc, etc)
3. opcode enums for requests
4. request/reply structures with size assertions
5. extension-specific events and errors

## wire protocol compliance

### structure layout

all protocol structures use `extern struct` for c abi compatibility:
- no implicit padding or reordering
- explicit padding fields where required
- exact byte layout matching x11 specification

### size assertions

compile-time size checks on all structures:
```zig
comptime {
    assert(@sizeOf(Request.Header) == 4);
    assert(@sizeOf(Reply.Header) == 8);
    assert(@sizeOf(Event.KeyPress) == 32);
    assert(@sizeOf(ErrorInfo) == 32);
}
```

### byte order handling

network byte order (big endian) required for multi-byte values:
- protocol version and length fields
- resource ids (window, pixmap, gc, etc)
- coordinates and dimensions
- color values

endianness conversion helpers provided for:
- u16 values (coordinates, counts)
- u32 values (resource ids, pixels)
- setup handshake byte order negotiation

### padding rules

structures follow x11 padding requirements:
- requests padded to 4-byte boundaries
- replies always 32 bytes minimum
- events always exactly 32 bytes
- errors always exactly 32 bytes
- variable-length data padded to 4 bytes

## memory model

### zero allocation guarantee

no heap allocation in core protocol operations:
- all structures are fixed-size stack values
- no dynamic arrays or slices
- user controls all memory allocation
- variable-length data handled by caller

### resource management

resource ids (u32) for all x11 objects:
- Window, Pixmap, GC, Font, Cursor, Colormap
- user generates ids from base + mask (provided in setup)
- no automatic cleanup or tracking
- explicit free operations required

### buffer handling

user provides buffers for variable-length data:
- property values (ChangeProperty, GetProperty)
- text strings (PolyText8, ImageText16)
- color arrays (QueryColors, AllocColorCells)
- atom lists (ListProperties)
- font names (ListFonts)

## error handling

### error union types

all protocol operations return zig error unions:
```zig
pub const X11Error = error{
    ConnectionFailed,
    AuthenticationFailed,
    SetupFailed,
    InvalidOpcode,
    InvalidResource,
    InvalidValue,
    // ... comprehensive error set
};
```

### wire error mapping

x11 error codes mapped to zig errors:
- Request → InvalidRequest
- Value → InvalidValue
- Window → InvalidWindow
- Pixmap → InvalidPixmap
- Atom → InvalidAtom
- Cursor → InvalidCursor
- Font → InvalidFont
- Match → MatchError
- Drawable → InvalidDrawable
- Access → AccessDenied
- Alloc → AllocationFailed
- Colormap → InvalidColormap
- GContext → InvalidGC
- IDChoice → InvalidIDChoice
- Name → InvalidName
- Length → InvalidLength
- Implementation → NotImplemented

### error correlation

sequence numbers track request/error correlation:
- every request has sequence number
- errors include sequence number
- user can match errors to requests

## authentication

### mit-magic-cookie

standard x11 authentication supported:
- reads `.Xauthority` file
- parses display number from `DISPLAY`
- provides auth name and data in setup
- validates setup response status

### connection handshake

full setup exchange:
1. client sends SetupRequest (byte order, version, auth)
2. server responds with SetupResponse (status, resources)
3. client validates version compatibility
4. client extracts resource id base and mask
5. client ready for protocol operations

## test coverage

### test organization

**80 test suites** with **171 total test cases:**

**protocol_test.zig** (28 tests)
- request structure sizes and opcodes
- reply structure sizes and formats
- event structure sizes and codes
- error structure validation
- enum value verification
- packed struct bitmask tests

**integration_test.zig** (2 exe tests)
- full client/server handshake
- window creation and mapping
- property operations
- error handling flows
- resource id generation

**validation/protocol_validation_test.zig** (23 tests)
- 4 request byte layout tests
- 5 reply byte layout tests
- 7 event byte layout tests (KeyPress, Expose, ButtonPress, MotionNotify, MapNotify, ConfigureNotify, PropertyNotify)
- 1 error byte layout test
- 2 bitmask validation tests
- 1 setup structure test
- 3 structure size checks

**validation/endianness_test.zig** (14 tests)
- byte order conversion (u16, u32)
- setup request endianness
- reply header endianness
- event field endianness
- resource id endianness

**validation/fuzzing_test.zig** (13 tests)
- random event parsing
- malformed request handling
- invalid opcode rejection
- buffer boundary checks

**wire_test.zig** (tests wire serialization)
- request serialization
- reply deserialization
- event parsing
- error parsing

**auth_test.zig** (tests authentication)
- xauthority file parsing
- display parsing
- auth data extraction

**resource_test.zig** (tests resource management)
- resource id generation
- base and mask application
- id uniqueness

**extension_test.zig** (tests extensions)
- render request/reply structures
- randr request/reply structures
- extension opcode verification
- extension type validation

### validation strategy

**compile-time validation:**
- structure size assertions
- type safety through enums
- bitmask correctness

**runtime validation:**
- wire protocol byte layout
- request/reply serialization
- event parsing
- error handling
- endianness conversion

**integration validation:**
- full request/reply cycles
- mock x11 server testing
- connection handshake
- resource management

## performance characteristics

### zero-cost abstractions

- compile-time dispatch for all operations
- no virtual calls or dynamic dispatch
- inline-able structure operations
- zero runtime overhead for type safety

### memory footprint

- fixed-size structures (4-36 bytes for requests)
- no hidden allocations
- user controls all memory
- predictable stack usage

### throughput

- minimal serialization overhead
- direct memory mapping where possible
- batch operations supported by user
- no request queuing or buffering

## usage patterns

### connection lifecycle

1. parse DISPLAY environment variable
2. connect to unix socket or tcp
3. send setup request with auth
4. validate setup response
5. extract resource base and mask
6. perform protocol operations
7. close connection

### window creation pattern

1. generate window id from base + mask
2. send CreateWindow request
3. send ChangeWindowAttributes if needed
4. send MapWindow to display
5. wait for MapNotify event
6. handle Expose events for drawing

### event handling pattern

1. read 32-byte event from socket
2. extract event code from byte 0
3. cast to appropriate event structure
4. process event data
5. continue event loop

### property manipulation pattern

1. intern atom name with InternAtom
2. send ChangeProperty with data
3. wait for PropertyNotify event
4. query with GetProperty if needed
5. process returned data

### graphics context pattern

1. generate gc id from base + mask
2. send CreateGC with initial values
3. send ChangeGC to modify attributes
4. use gc in drawing operations
5. send FreeGC when done

## comparison to alternatives

### vs xlib

**advantages:**
- no global state
- no hidden allocations
- type-safe enums and bitmasks
- compile-time error checking
- explicit control flow
- modern error handling

**trade-offs:**
- lower level (user handles more details)
- no convenience wrappers
- user manages all memory

### vs xcb

**advantages:**
- zig-native (better language integration)
- simpler api surface
- compile-time safety
- no code generation needed
- easier to extend

**trade-offs:**
- smaller ecosystem
- fewer language bindings
- less mature

### vs wayland

**different use case:**
- x11 still dominant on linux desktops
- x11 required for legacy apps
- wayland is different protocol
- x11 simpler for many use cases

## future enhancements

### planned features

**higher-level abstractions:**
- connection pool management
- async request/reply handling
- event dispatcher with callbacks
- resource lifecycle tracking
- common window creation helpers

**performance optimizations:**
- request batching utilities
- reply caching layer
- zero-copy serialization paths
- benchmark suite

**additional examples:**
- simple window manager
- image viewer
- drawing application
- terminal emulator basics

**expanded extension support:**
- remaining extension request/reply structures
- extension-specific events
- extension error handling

### compatibility layer

potential xlib/xcb compatibility:
- wrapper functions matching xlib api
- drop-in replacement headers
- migration tooling

## contributing

priority areas for contribution:
1. test coverage expansion
2. extension implementations
3. documentation and examples
4. performance benchmarks
5. platform compatibility

## references

**x11 specification:**
- x11r6 protocol specification
- icccm (inter-client communication conventions)
- ewmh (extended window manager hints)

**extension specifications:**
- render extension specification
- randr extension specification
- xfixes extension specification
- damage extension specification
- shape extension specification
- composite extension specification
- xinput2 extension specification
- glx extension specification

**zig resources:**
- zig language reference (>= 0.15.1)
- zig standard library documentation
- zig build system guide

## license

(specify license)
