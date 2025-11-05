const std = @import("std");

pub const X11Error = error{
    Request,
    Value,
    Window,
    Pixmap,
    Atom,
    Cursor,
    Font,
    Match,
    Drawable,
    Access,
    Alloc,
    Colormap,
    GContext,
    IDChoice,
    Name,
    Length,
    Implementation,
    UnknownOpcode,
    InvalidMessage,
    AuthenticationFailed,
} || std.mem.Allocator.Error || std.posix.WriteError || std.posix.ReadError;

pub const CoreOpcode = enum(u8) {
    CreateWindow = 1,
    ChangeWindowAttributes = 2,
    GetWindowAttributes = 3,
    DestroyWindow = 4,
    DestroySubwindows = 5,
    ChangeSaveSet = 6,
    ReparentWindow = 7,
    MapWindow = 8,
    MapSubwindows = 9,
    UnmapWindow = 10,
    UnmapSubwindows = 11,
    ConfigureWindow = 12,
    CirculateWindow = 13,
    GetGeometry = 14,
    QueryTree = 15,
    InternAtom = 16,
    GetAtomName = 17,
    ChangeProperty = 18,
    DeleteProperty = 19,
    GetProperty = 20,
    ListProperties = 21,
    SetSelectionOwner = 22,
    GetSelectionOwner = 23,
    ConvertSelection = 24,
    SendEvent = 25,
    GrabPointer = 26,
    UngrabPointer = 27,
    GrabButton = 28,
    UngrabButton = 29,
    ChangeActivePointerGrab = 30,
    GrabKeyboard = 31,
    UngrabKeyboard = 32,
    GrabKey = 33,
    UngrabKey = 34,
    AllowEvents = 35,
    GrabServer = 36,
    UngrabServer = 37,
    QueryPointer = 38,
    GetMotionEvents = 39,
    TranslateCoordinates = 40,
    WarpPointer = 41,
    SetInputFocus = 42,
    GetInputFocus = 43,
    QueryKeymap = 44,
    OpenFont = 45,
    CloseFont = 46,
    QueryFont = 47,
    QueryTextExtents = 48,
    ListFonts = 49,
    ListFontsWithInfo = 50,
    SetFontPath = 51,
    GetFontPath = 52,
    CreatePixmap = 53,
    FreePixmap = 54,
    CreateGC = 55,
    ChangeGC = 56,
    CopyGC = 57,
    SetDashes = 58,
    SetClipRectangles = 59,
    FreeGC = 60,
    ClearArea = 61,
    CopyArea = 62,
    CopyPlane = 63,
    PolyPoint = 64,
    PolyLine = 65,
    PolySegment = 66,
    PolyRectangle = 67,
    PolyArc = 68,
    FillPoly = 69,
    PolyFillRectangle = 70,
    PolyFillArc = 71,
    PutImage = 72,
    GetImage = 73,
    PolyText8 = 74,
    PolyText16 = 75,
    ImageText8 = 76,
    ImageText16 = 77,
    CreateColormap = 78,
    FreeColormap = 79,
    CopyColormapAndFree = 80,
    InstallColormap = 81,
    UninstallColormap = 82,
    ListInstalledColormaps = 83,
    AllocColor = 84,
    AllocNamedColor = 85,
    AllocColorCells = 86,
    AllocColorPlanes = 87,
    FreeColors = 88,
    StoreColors = 89,
    StoreNamedColor = 90,
    QueryColors = 91,
    LookupColor = 92,
    CreateCursor = 93,
    CreateGlyphCursor = 94,
    FreeCursor = 95,
    RecolorCursor = 96,
    QueryBestSize = 97,
    QueryExtension = 98,
    ListExtensions = 99,
    ChangeKeyboardMapping = 100,
    GetKeyboardMapping = 101,
    ChangeKeyboardControl = 102,
    GetKeyboardControl = 103,
    Bell = 104,
    ChangePointerControl = 105,
    GetPointerControl = 106,
    SetScreenSaver = 107,
    GetScreenSaver = 108,
    ChangeHosts = 109,
    ListHosts = 110,
    SetAccessControl = 111,
    SetCloseDownMode = 112,
    KillClient = 113,
    RotateProperties = 114,
    ForceScreenSaver = 115,
    SetPointerMapping = 116,
    GetPointerMapping = 117,
    SetModifierMapping = 118,
    GetModifierMapping = 119,
    NoOperation = 127,
    _,
};

pub const EventCode = enum(u8) {
    KeyPress = 2,
    KeyRelease = 3,
    ButtonPress = 4,
    ButtonRelease = 5,
    MotionNotify = 6,
    EnterNotify = 7,
    LeaveNotify = 8,
    FocusIn = 9,
    FocusOut = 10,
    KeymapNotify = 11,
    Expose = 12,
    GraphicsExposure = 13,
    NoExposure = 14,
    VisibilityNotify = 15,
    CreateNotify = 16,
    DestroyNotify = 17,
    UnmapNotify = 18,
    MapNotify = 19,
    MapRequest = 20,
    ReparentNotify = 21,
    ConfigureNotify = 22,
    ConfigureRequest = 23,
    GravityNotify = 24,
    ResizeRequest = 25,
    CirculateNotify = 26,
    CirculateRequest = 27,
    PropertyNotify = 28,
    SelectionClear = 29,
    SelectionRequest = 30,
    SelectionNotify = 31,
    ColormapNotify = 32,
    ClientMessage = 33,
    MappingNotify = 34,
    _,
};

pub const ErrorCode = enum(u8) {
    Request = 1,
    Value = 2,
    Window = 3,
    Pixmap = 4,
    Atom = 5,
    Cursor = 6,
    Font = 7,
    Match = 8,
    Drawable = 9,
    Access = 10,
    Alloc = 11,
    Colormap = 12,
    GContext = 13,
    IDChoice = 14,
    Name = 15,
    Length = 16,
    Implementation = 17,
    _,
};

pub const WindowClass = enum(u16) {
    CopyFromParent = 0,
    InputOutput = 1,
    InputOnly = 2,
    _,
};

pub const BackingStore = enum(u8) {
    NotUseful = 0,
    WhenMapped = 1,
    Always = 2,
    _,
};

pub const StackMode = enum(u8) {
    Above = 0,
    Below = 1,
    TopIf = 2,
    BottomIf = 3,
    Opposite = 4,
    _,
};

pub const BitGravity = enum(u8) {
    Forget = 0,
    NorthWest = 1,
    North = 2,
    NorthEast = 3,
    West = 4,
    Center = 5,
    East = 6,
    SouthWest = 7,
    South = 8,
    SouthEast = 9,
    Static = 10,
    _,
};

pub const WinGravity = enum(u8) {
    Unmap = 0,
    NorthWest = 1,
    North = 2,
    NorthEast = 3,
    West = 4,
    Center = 5,
    East = 6,
    SouthWest = 7,
    South = 8,
    SouthEast = 9,
    Static = 10,
    _,
};

pub const MapState = enum(u8) {
    Unmapped = 0,
    Unviewable = 1,
    Viewable = 2,
    _,
};

pub const PropertyMode = enum(u8) {
    Replace = 0,
    Prepend = 1,
    Append = 2,
    _,
};

pub const EventMask = packed struct(u32) {
    key_press: bool = false,
    key_release: bool = false,
    button_press: bool = false,
    button_release: bool = false,
    enter_window: bool = false,
    leave_window: bool = false,
    pointer_motion: bool = false,
    pointer_motion_hint: bool = false,
    button1_motion: bool = false,
    button2_motion: bool = false,
    button3_motion: bool = false,
    button4_motion: bool = false,
    button5_motion: bool = false,
    button_motion: bool = false,
    keymap_state: bool = false,
    exposure: bool = false,
    visibility_change: bool = false,
    structure_notify: bool = false,
    resize_redirect: bool = false,
    substructure_notify: bool = false,
    substructure_redirect: bool = false,
    focus_change: bool = false,
    property_change: bool = false,
    colormap_change: bool = false,
    owner_grab_button: bool = false,
    _pad: u7 = 0,
};

pub const CWMask = packed struct(u32) {
    back_pixmap: bool = false,
    back_pixel: bool = false,
    border_pixmap: bool = false,
    border_pixel: bool = false,
    bit_gravity: bool = false,
    win_gravity: bool = false,
    backing_store: bool = false,
    backing_planes: bool = false,
    backing_pixel: bool = false,
    override_redirect: bool = false,
    save_under: bool = false,
    event_mask: bool = false,
    do_not_propagate_mask: bool = false,
    colormap: bool = false,
    cursor: bool = false,
    _pad: u17 = 0,
};

pub const ConfigureWindowMask = packed struct(u16) {
    x: bool = false,
    y: bool = false,
    width: bool = false,
    height: bool = false,
    border_width: bool = false,
    sibling: bool = false,
    stack_mode: bool = false,
    _pad: u9 = 0,
};

pub const GCMask = packed struct(u32) {
    function: bool = false,
    plane_mask: bool = false,
    foreground: bool = false,
    background: bool = false,
    line_width: bool = false,
    line_style: bool = false,
    cap_style: bool = false,
    join_style: bool = false,
    fill_style: bool = false,
    fill_rule: bool = false,
    tile: bool = false,
    stipple: bool = false,
    tile_stipple_x_origin: bool = false,
    tile_stipple_y_origin: bool = false,
    font: bool = false,
    subwindow_mode: bool = false,
    graphics_exposures: bool = false,
    clip_x_origin: bool = false,
    clip_y_origin: bool = false,
    clip_mask: bool = false,
    dash_offset: bool = false,
    dash_list: bool = false,
    arc_mode: bool = false,
    _pad: u9 = 0,
};

pub const GCFunction = enum(u8) {
    Clear = 0,
    And = 1,
    AndReverse = 2,
    Copy = 3,
    AndInverted = 4,
    Noop = 5,
    Xor = 6,
    Or = 7,
    Nor = 8,
    Equiv = 9,
    Invert = 10,
    OrReverse = 11,
    CopyInverted = 12,
    OrInverted = 13,
    Nand = 14,
    Set = 15,
    _,
};

pub const GrabMode = enum(u8) {
    Sync = 0,
    Async = 1,
    _,
};

pub const VisualClass = enum(u8) {
    StaticGray = 0,
    GrayScale = 1,
    StaticColor = 2,
    PseudoColor = 3,
    TrueColor = 4,
    DirectColor = 5,
    _,
};

pub const ImageFormat = enum(u8) {
    Bitmap = 0,
    XYPixmap = 1,
    ZPixmap = 2,
    _,
};

pub const LineStyle = enum(u8) {
    Solid = 0,
    OnOffDash = 1,
    DoubleDash = 2,
    _,
};

pub const CapStyle = enum(u8) {
    NotLast = 0,
    Butt = 1,
    Round = 2,
    Projecting = 3,
    _,
};

pub const JoinStyle = enum(u8) {
    Miter = 0,
    Round = 1,
    Bevel = 2,
    _,
};

pub const FillStyle = enum(u8) {
    Solid = 0,
    Tiled = 1,
    Stippled = 2,
    OpaqueStippled = 3,
    _,
};

pub const FillRule = enum(u8) {
    EvenOdd = 0,
    Winding = 1,
    _,
};

pub const SubwindowMode = enum(u8) {
    ClipByChildren = 0,
    IncludeInferiors = 1,
    _,
};

pub const ArcMode = enum(u8) {
    Chord = 0,
    PieSlice = 1,
    _,
};

pub const CoordMode = enum(u8) {
    Origin = 0,
    Previous = 1,
    _,
};

pub const PolyShape = enum(u8) {
    Complex = 0,
    Nonconvex = 1,
    Convex = 2,
    _,
};

pub const ClipOrdering = enum(u8) {
    Unsorted = 0,
    YSorted = 1,
    YXSorted = 2,
    YXBanded = 3,
    _,
};

pub const ColormapAlloc = enum(u8) {
    None = 0,
    All = 1,
    _,
};

pub const MappingRequest = enum(u8) {
    Modifier = 0,
    Keyboard = 1,
    Pointer = 2,
    _,
};

pub const Place = enum(u8) {
    Top = 0,
    Bottom = 1,
    _,
};

pub const Visibility = enum(u8) {
    Unobscured = 0,
    PartiallyObscured = 1,
    FullyObscured = 2,
    _,
};

pub const CirculateDirection = enum(u8) {
    RaiseLowest = 0,
    LowerHighest = 1,
    _,
};

pub const FontDraw = enum(u8) {
    LeftToRight = 0,
    RightToLeft = 1,
    _,
};

pub const AllowEventsMode = enum(u8) {
    AsyncPointer = 0,
    SyncPointer = 1,
    ReplayPointer = 2,
    AsyncKeyboard = 3,
    SyncKeyboard = 4,
    ReplayKeyboard = 5,
    AsyncBoth = 6,
    SyncBoth = 7,
    _,
};

pub const FocusMode = enum(u8) {
    Normal = 0,
    WhileGrabbed = 1,
    Grab = 2,
    Ungrab = 3,
    _,
};

pub const FocusDetail = enum(u8) {
    Ancestor = 0,
    Virtual = 1,
    Inferior = 2,
    Nonlinear = 3,
    NonlinearVirtual = 4,
    Pointer = 5,
    PointerRoot = 6,
    None = 7,
    _,
};

pub const InputFocus = enum(u32) {
    None = 0,
    PointerRoot = 1,
    Parent = 2,
    FollowKeyboard = 3,
    _,
};

pub const QueryBestSizeClass = enum(u8) {
    Cursor = 0,
    Tile = 1,
    Stipple = 2,
    _,
};

pub const HostMode = enum(u8) {
    Insert = 0,
    Delete = 1,
    _,
};

pub const HostFamily = enum(u8) {
    Internet = 0,
    DECnet = 1,
    Chaos = 2,
    ServerInterpreted = 5,
    InternetV6 = 6,
    _,
};

pub const AccessControl = enum(u8) {
    Disable = 0,
    Enable = 1,
    _,
};

pub const CloseDownMode = enum(u8) {
    Destroy = 0,
    RetainPermanent = 1,
    RetainTemporary = 2,
    _,
};

pub const ScreenSaver = enum(u8) {
    Reset = 0,
    Activate = 1,
    _,
};

pub const ColormapState = enum(u8) {
    Uninstalled = 0,
    Installed = 1,
    _,
};

pub const ButtonMask = packed struct(u16) {
    button1: bool = false,
    button2: bool = false,
    button3: bool = false,
    button4: bool = false,
    button5: bool = false,
    shift: bool = false,
    lock: bool = false,
    control: bool = false,
    mod1: bool = false,
    mod2: bool = false,
    mod3: bool = false,
    mod4: bool = false,
    mod5: bool = false,
    _pad: u3 = 0,
};

pub const Point = extern struct {
    x: i16,
    y: i16,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 4);
    }
};

pub const Rectangle = extern struct {
    x: i16,
    y: i16,
    width: u16,
    height: u16,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 8);
    }
};

pub const Arc = extern struct {
    x: i16,
    y: i16,
    width: u16,
    height: u16,
    angle1: i16,
    angle2: i16,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 12);
    }
};

pub const ErrorInfo = extern struct {
    code: ErrorCode,
    pad0: u8 = 0,
    sequence: u16,
    resource_id: u32,
    minor_opcode: u16,
    major_opcode: u8,
    pad1: u8 = 0,
    pad2: [20]u8 = [_]u8{0} ** 20,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 32);
    }

    pub fn toError(self: @This()) X11Error {
        return switch (self.code) {
            .Request => error.Request,
            .Value => error.Value,
            .Window => error.Window,
            .Pixmap => error.Pixmap,
            .Atom => error.Atom,
            .Cursor => error.Cursor,
            .Font => error.Font,
            .Match => error.Match,
            .Drawable => error.Drawable,
            .Access => error.Access,
            .Alloc => error.Alloc,
            .Colormap => error.Colormap,
            .GContext => error.GContext,
            .IDChoice => error.IDChoice,
            .Name => error.Name,
            .Length => error.Length,
            .Implementation => error.Implementation,
            _ => error.Request,
        };
    }
};

pub const Request = struct {
    pub const Header = extern struct {
        opcode: u8,
        detail: u8,
        length: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const CreateWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CreateWindow),
        depth: u8,
        length: u16,
        wid: u32,
        parent: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        border_width: u16,
        class: WindowClass,
        visual: u32,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const MapWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.MapWindow),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetGeometry = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetGeometry),
        pad0: u8 = 0,
        length: u16 = 2,
        drawable: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const UnmapWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UnmapWindow),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const DestroyWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.DestroyWindow),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ConfigureWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ConfigureWindow),
        pad0: u8 = 0,
        length: u16,
        window: u32,
        value_mask: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const InternAtom = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.InternAtom),
        only_if_exists: u8,
        length: u16,
        name_len: u16,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetAtomName = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetAtomName),
        pad0: u8 = 0,
        length: u16 = 2,
        atom: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ChangeProperty = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeProperty),
        mode: PropertyMode,
        length: u16,
        window: u32,
        property: u32,
        type: u32,
        format: u8,
        pad0: [3]u8 = [_]u8{0} ** 3,
        data_len: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const DeleteProperty = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.DeleteProperty),
        pad0: u8 = 0,
        length: u16 = 3,
        window: u32,
        property: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetProperty = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetProperty),
        delete: u8,
        length: u16 = 6,
        window: u32,
        property: u32,
        type: u32,
        long_offset: u32,
        long_length: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const CreateGC = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CreateGC),
        pad0: u8 = 0,
        length: u16,
        cid: u32,
        drawable: u32,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const ChangeGC = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeGC),
        pad0: u8 = 0,
        length: u16,
        gc: u32,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const FreeGC = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.FreeGC),
        pad0: u8 = 0,
        length: u16 = 2,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ClearArea = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ClearArea),
        exposures: u8,
        length: u16 = 4,
        window: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const CopyArea = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CopyArea),
        pad0: u8 = 0,
        length: u16 = 7,
        src_drawable: u32,
        dst_drawable: u32,
        gc: u32,
        src_x: i16,
        src_y: i16,
        dst_x: i16,
        dst_y: i16,
        width: u16,
        height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 28);
        }
    };

    pub const PolyPoint = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyPoint),
        coord_mode: u8,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const PolyLine = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyLine),
        coord_mode: u8,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const PolyRectangle = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyRectangle),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const FillPoly = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.FillPoly),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,
        shape: u8,
        coord_mode: u8,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const PolyFillRectangle = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyFillRectangle),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const QueryPointer = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryPointer),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ChangeWindowAttributes = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeWindowAttributes),
        pad0: u8 = 0,
        length: u16,
        window: u32,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetWindowAttributes = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetWindowAttributes),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const DestroySubwindows = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.DestroySubwindows),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ChangeSaveSet = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeSaveSet),
        mode: u8,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ReparentWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ReparentWindow),
        pad0: u8 = 0,
        length: u16 = 4,
        window: u32,
        parent: u32,
        x: i16,
        y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const MapSubwindows = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.MapSubwindows),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const UnmapSubwindows = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UnmapSubwindows),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CirculateWindow = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CirculateWindow),
        direction: u8,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const QueryTree = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryTree),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListProperties = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ListProperties),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetSelectionOwner = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetSelectionOwner),
        pad0: u8 = 0,
        length: u16 = 4,
        owner: u32,
        selection: u32,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const GetSelectionOwner = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetSelectionOwner),
        pad0: u8 = 0,
        length: u16 = 2,
        selection: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ConvertSelection = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ConvertSelection),
        pad0: u8 = 0,
        length: u16 = 6,
        requestor: u32,
        selection: u32,
        target: u32,
        property: u32,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const SendEvent = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SendEvent),
        propagate: u8,
        length: u16 = 11,
        destination: u32,
        event_mask: u32,
        event: [32]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 44);
        }
    };

    pub const GrabPointer = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GrabPointer),
        owner_events: u8,
        length: u16 = 6,
        grab_window: u32,
        event_mask: u16,
        pointer_mode: u8,
        keyboard_mode: u8,
        confine_to: u32,
        cursor: u32,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const UngrabPointer = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UngrabPointer),
        pad0: u8 = 0,
        length: u16 = 2,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GrabButton = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GrabButton),
        owner_events: u8,
        length: u16 = 6,
        grab_window: u32,
        event_mask: u16,
        pointer_mode: u8,
        keyboard_mode: u8,
        confine_to: u32,
        cursor: u32,
        button: u8,
        pad1: u8 = 0,
        modifiers: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const UngrabButton = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UngrabButton),
        button: u8,
        length: u16 = 3,
        grab_window: u32,
        modifiers: u16,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const ChangeActivePointerGrab = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeActivePointerGrab),
        pad0: u8 = 0,
        length: u16 = 4,
        cursor: u32,
        time: u32,
        event_mask: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const GrabKeyboard = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GrabKeyboard),
        owner_events: u8,
        length: u16 = 4,
        grab_window: u32,
        time: u32,
        pointer_mode: u8,
        keyboard_mode: u8,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const UngrabKeyboard = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UngrabKeyboard),
        pad0: u8 = 0,
        length: u16 = 2,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GrabKey = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GrabKey),
        owner_events: u8,
        length: u16 = 4,
        grab_window: u32,
        modifiers: u16,
        key: u8,
        pointer_mode: u8,
        keyboard_mode: u8,
        pad0: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const UngrabKey = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UngrabKey),
        key: u8,
        length: u16 = 3,
        grab_window: u32,
        modifiers: u16,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const AllowEvents = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.AllowEvents),
        mode: u8,
        length: u16 = 2,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GrabServer = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GrabServer),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const UngrabServer = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UngrabServer),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const GetMotionEvents = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetMotionEvents),
        pad0: u8 = 0,
        length: u16 = 4,
        window: u32,
        start: u32,
        stop: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const TranslateCoordinates = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.TranslateCoordinates),
        pad0: u8 = 0,
        length: u16 = 4,
        src_window: u32,
        dst_window: u32,
        src_x: i16,
        src_y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const WarpPointer = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.WarpPointer),
        pad0: u8 = 0,
        length: u16 = 6,
        src_window: u32,
        dst_window: u32,
        src_x: i16,
        src_y: i16,
        src_width: u16,
        src_height: u16,
        dst_x: i16,
        dst_y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const SetInputFocus = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetInputFocus),
        revert_to: u8,
        length: u16 = 3,
        focus: u32,
        time: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetInputFocus = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetInputFocus),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const QueryKeymap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryKeymap),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const OpenFont = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.OpenFont),
        pad0: u8 = 0,
        length: u16,
        fid: u32,
        name_len: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CloseFont = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CloseFont),
        pad0: u8 = 0,
        length: u16 = 2,
        font: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const QueryFont = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryFont),
        pad0: u8 = 0,
        length: u16 = 2,
        font: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const QueryTextExtents = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryTextExtents),
        odd_length: u8,
        length: u16,
        font: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListFonts = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ListFonts),
        pad0: u8 = 0,
        length: u16,
        max_names: u16,
        pattern_len: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListFontsWithInfo = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ListFontsWithInfo),
        pad0: u8 = 0,
        length: u16,
        max_names: u16,
        pattern_len: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetFontPath = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetFontPath),
        pad0: u8 = 0,
        length: u16,
        num_strs: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetFontPath = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetFontPath),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const CreatePixmap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CreatePixmap),
        depth: u8,
        length: u16 = 4,
        pid: u32,
        drawable: u32,
        width: u16,
        height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const FreePixmap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.FreePixmap),
        pad0: u8 = 0,
        length: u16 = 2,
        pixmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CopyGC = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CopyGC),
        pad0: u8 = 0,
        length: u16 = 4,
        src_gc: u32,
        dst_gc: u32,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const SetDashes = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetDashes),
        pad0: u8 = 0,
        length: u16,
        gc: u32,
        dash_offset: u16,
        dashes_len: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const SetClipRectangles = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetClipRectangles),
        ordering: u8,
        length: u16,
        gc: u32,
        clip_x_origin: i16,
        clip_y_origin: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CopyPlane = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CopyPlane),
        pad0: u8 = 0,
        length: u16 = 8,
        src_drawable: u32,
        dst_drawable: u32,
        gc: u32,
        src_x: i16,
        src_y: i16,
        dst_x: i16,
        dst_y: i16,
        width: u16,
        height: u16,
        bit_plane: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const PolySegment = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolySegment),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const PolyArc = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyArc),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const PolyFillArc = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyFillArc),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const PutImage = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PutImage),
        format: u8,
        length: u16,
        drawable: u32,
        gc: u32,
        width: u16,
        height: u16,
        dst_x: i16,
        dst_y: i16,
        left_pad: u8,
        depth: u8,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const GetImage = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetImage),
        format: u8,
        length: u16 = 5,
        drawable: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        plane_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const PolyText8 = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyText8),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,
        x: i16,
        y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const PolyText16 = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.PolyText16),
        pad0: u8 = 0,
        length: u16,
        drawable: u32,
        gc: u32,
        x: i16,
        y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const ImageText8 = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ImageText8),
        string_len: u8,
        length: u16,
        drawable: u32,
        gc: u32,
        x: i16,
        y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const ImageText16 = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ImageText16),
        string_len: u8,
        length: u16,
        drawable: u32,
        gc: u32,
        x: i16,
        y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const CreateColormap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CreateColormap),
        alloc: u8,
        length: u16 = 4,
        mid: u32,
        window: u32,
        visual: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const FreeColormap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.FreeColormap),
        pad0: u8 = 0,
        length: u16 = 2,
        cmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CopyColormapAndFree = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CopyColormapAndFree),
        pad0: u8 = 0,
        length: u16 = 3,
        mid: u32,
        src_cmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const InstallColormap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.InstallColormap),
        pad0: u8 = 0,
        length: u16 = 2,
        cmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const UninstallColormap = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.UninstallColormap),
        pad0: u8 = 0,
        length: u16 = 2,
        cmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListInstalledColormaps = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ListInstalledColormaps),
        pad0: u8 = 0,
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const AllocColor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.AllocColor),
        pad0: u8 = 0,
        length: u16 = 4,
        cmap: u32,
        red: u16,
        green: u16,
        blue: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const AllocNamedColor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.AllocNamedColor),
        pad0: u8 = 0,
        length: u16,
        cmap: u32,
        name_len: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const AllocColorCells = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.AllocColorCells),
        contiguous: u8,
        length: u16 = 3,
        cmap: u32,
        colors: u16,
        planes: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const AllocColorPlanes = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.AllocColorPlanes),
        contiguous: u8,
        length: u16 = 4,
        cmap: u32,
        colors: u16,
        reds: u16,
        greens: u16,
        blues: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const FreeColors = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.FreeColors),
        pad0: u8 = 0,
        length: u16,
        cmap: u32,
        plane_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const StoreColors = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.StoreColors),
        pad0: u8 = 0,
        length: u16,
        cmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const StoreNamedColor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.StoreNamedColor),
        flags: u8,
        length: u16,
        cmap: u32,
        pixel: u32,
        name_len: u16,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const QueryColors = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryColors),
        pad0: u8 = 0,
        length: u16,
        cmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const LookupColor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.LookupColor),
        pad0: u8 = 0,
        length: u16,
        cmap: u32,
        name_len: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CreateCursor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CreateCursor),
        pad0: u8 = 0,
        length: u16 = 8,
        cid: u32,
        source: u32,
        mask: u32,
        fore_red: u16,
        fore_green: u16,
        fore_blue: u16,
        back_red: u16,
        back_green: u16,
        back_blue: u16,
        x: u16,
        y: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CreateGlyphCursor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.CreateGlyphCursor),
        pad0: u8 = 0,
        length: u16 = 8,
        cid: u32,
        source_font: u32,
        mask_font: u32,
        source_char: u16,
        mask_char: u16,
        fore_red: u16,
        fore_green: u16,
        fore_blue: u16,
        back_red: u16,
        back_green: u16,
        back_blue: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const FreeCursor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.FreeCursor),
        pad0: u8 = 0,
        length: u16 = 2,
        cursor: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const RecolorCursor = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.RecolorCursor),
        pad0: u8 = 0,
        length: u16 = 5,
        cursor: u32,
        fore_red: u16,
        fore_green: u16,
        fore_blue: u16,
        back_red: u16,
        back_green: u16,
        back_blue: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const QueryBestSize = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryBestSize),
        class: u8,
        length: u16 = 3,
        drawable: u32,
        width: u16,
        height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const QueryExtension = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.QueryExtension),
        pad0: u8 = 0,
        length: u16,
        name_len: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListExtensions = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ListExtensions),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const ChangeKeyboardMapping = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeKeyboardMapping),
        keycode_count: u8,
        length: u16,
        first_keycode: u8,
        keysyms_per_keycode: u8,
        pad0: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetKeyboardMapping = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetKeyboardMapping),
        pad0: u8 = 0,
        length: u16 = 2,
        first_keycode: u8,
        count: u8,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ChangeKeyboardControl = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeKeyboardControl),
        pad0: u8 = 0,
        length: u16,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetKeyboardControl = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetKeyboardControl),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const Bell = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.Bell),
        percent: i8,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const ChangePointerControl = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangePointerControl),
        pad0: u8 = 0,
        length: u16 = 3,
        acceleration_numerator: i16,
        acceleration_denominator: i16,
        threshold: i16,
        do_acceleration: u8,
        do_threshold: u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetPointerControl = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetPointerControl),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const SetScreenSaver = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetScreenSaver),
        pad0: u8 = 0,
        length: u16 = 3,
        timeout: i16,
        interval: i16,
        prefer_blanking: u8,
        allow_exposures: u8,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetScreenSaver = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetScreenSaver),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const ChangeHosts = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ChangeHosts),
        mode: u8,
        length: u16,
        family: u8,
        pad0: u8 = 0,
        address_len: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListHosts = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ListHosts),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const SetAccessControl = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetAccessControl),
        mode: u8,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const SetCloseDownMode = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetCloseDownMode),
        mode: u8,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const KillClient = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.KillClient),
        pad0: u8 = 0,
        length: u16 = 2,
        resource: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const RotateProperties = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.RotateProperties),
        pad0: u8 = 0,
        length: u16,
        window: u32,
        num_properties: u16,
        delta: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const ForceScreenSaver = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.ForceScreenSaver),
        mode: u8,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const SetPointerMapping = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetPointerMapping),
        map_len: u8,
        length: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const GetPointerMapping = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetPointerMapping),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const SetModifierMapping = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.SetModifierMapping),
        keycodes_per_modifier: u8,
        length: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const GetModifierMapping = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.GetModifierMapping),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const NoOperation = extern struct {
        opcode: u8 = @intFromEnum(CoreOpcode.NoOperation),
        pad0: u8 = 0,
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };
};

pub const Reply = struct {
    pub const Header = extern struct {
        reply_type: u8 = 1,
        detail: u8,
        sequence: u16,
        length: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetGeometry = extern struct {
        reply_type: u8 = 1,
        depth: u8,
        sequence: u16,
        length: u32 = 0,
        root: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        border_width: u16,
        pad0: [10]u8 = [_]u8{0} ** 10,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const InternAtom = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        atom: u32,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetAtomName = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        name_len: u16,
        pad1: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetProperty = extern struct {
        reply_type: u8 = 1,
        format: u8,
        sequence: u16,
        length: u32,
        type: u32,
        bytes_after: u32,
        value_len: u32,
        pad0: [12]u8 = [_]u8{0} ** 12,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryPointer = extern struct {
        reply_type: u8 = 1,
        same_screen: u8,
        sequence: u16,
        length: u32 = 0,
        root: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        win_x: i16,
        win_y: i16,
        mask: u16,
        pad0: [6]u8 = [_]u8{0} ** 6,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetWindowAttributes = extern struct {
        reply_type: u8 = 1,
        backing_store: u8,
        sequence: u16,
        length: u32 = 3,
        visual: u32,
        class: u16,
        bit_gravity: u8,
        win_gravity: u8,
        backing_planes: u32,
        backing_pixel: u32,
        save_under: u8,
        map_is_installed: u8,
        map_state: u8,
        override_redirect: u8,
        colormap: u32,
        all_event_masks: u32,
        your_event_mask: u32,
        do_not_propagate_mask: u16,
        pad0: [2]u8 = [_]u8{0} ** 2,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 44);
        }
    };

    pub const QueryTree = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        root: u32,
        parent: u32,
        children_len: u16,
        pad1: [14]u8 = [_]u8{0} ** 14,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListProperties = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        atoms_len: u16,
        pad1: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetSelectionOwner = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        owner: u32,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GrabPointer = extern struct {
        reply_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32 = 0,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GrabKeyboard = extern struct {
        reply_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32 = 0,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetMotionEvents = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        events_len: u32,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const TranslateCoordinates = extern struct {
        reply_type: u8 = 1,
        same_screen: u8,
        sequence: u16,
        length: u32 = 0,
        child: u32,
        dst_x: i16,
        dst_y: i16,
        pad0: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetInputFocus = extern struct {
        reply_type: u8 = 1,
        revert_to: u8,
        sequence: u16,
        length: u32 = 0,
        focus: u32,
        pad0: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryKeymap = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 2,
        keys: [32]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 40);
        }
    };

    pub const QueryFont = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        min_bounds: [12]u8,
        pad1: [4]u8 = [_]u8{0} ** 4,
        max_bounds: [12]u8,
        pad2: [4]u8 = [_]u8{0} ** 4,
        min_char_or_byte2: u16,
        max_char_or_byte2: u16,
        default_char: u16,
        properties_len: u16,
        draw_direction: u8,
        min_byte1: u8,
        max_byte1: u8,
        all_chars_exist: u8,
        font_ascent: i16,
        font_descent: i16,
        char_infos_len: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 60);
        }
    };

    pub const QueryTextExtents = extern struct {
        reply_type: u8 = 1,
        draw_direction: u8,
        sequence: u16,
        length: u32 = 0,
        font_ascent: i16,
        font_descent: i16,
        overall_ascent: i16,
        overall_descent: i16,
        overall_width: i32,
        overall_left: i32,
        overall_right: i32,
        pad0: [4]u8 = [_]u8{0} ** 4,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListFonts = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        names_len: u16,
        pad1: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListFontsWithInfo = extern struct {
        reply_type: u8 = 1,
        name_len: u8,
        sequence: u16,
        length: u32,
        min_bounds: [12]u8,
        pad0: [4]u8 = [_]u8{0} ** 4,
        max_bounds: [12]u8,
        pad1: [4]u8 = [_]u8{0} ** 4,
        min_char_or_byte2: u16,
        max_char_or_byte2: u16,
        default_char: u16,
        properties_len: u16,
        draw_direction: u8,
        min_byte1: u8,
        max_byte1: u8,
        all_chars_exist: u8,
        font_ascent: i16,
        font_descent: i16,
        replies_hint: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 60);
        }
    };

    pub const GetFontPath = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        path_len: u16,
        pad1: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetImage = extern struct {
        reply_type: u8 = 1,
        depth: u8,
        sequence: u16,
        length: u32,
        visual: u32,
        pad0: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListInstalledColormaps = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        cmaps_len: u16,
        pad1: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const AllocColor = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        red: u16,
        green: u16,
        blue: u16,
        pad1: u16 = 0,
        pixel: u32,
        pad2: [12]u8 = [_]u8{0} ** 12,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const AllocNamedColor = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        pixel: u32,
        exact_red: u16,
        exact_green: u16,
        exact_blue: u16,
        visual_red: u16,
        visual_green: u16,
        visual_blue: u16,
        pad1: [8]u8 = [_]u8{0} ** 8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const AllocColorCells = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        pixels_len: u16,
        masks_len: u16,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const AllocColorPlanes = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        pixels_len: u16,
        pad1: u16 = 0,
        red_mask: u32,
        green_mask: u32,
        blue_mask: u32,
        pad2: [8]u8 = [_]u8{0} ** 8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryColors = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32,
        colors_len: u16,
        pad1: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const LookupColor = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        exact_red: u16,
        exact_green: u16,
        exact_blue: u16,
        visual_red: u16,
        visual_green: u16,
        visual_blue: u16,
        pad1: [12]u8 = [_]u8{0} ** 12,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryBestSize = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        width: u16,
        height: u16,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryExtension = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        present: u8,
        major_opcode: u8,
        first_event: u8,
        first_error: u8,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListExtensions = extern struct {
        reply_type: u8 = 1,
        num_strs: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetKeyboardMapping = extern struct {
        reply_type: u8 = 1,
        keysyms_per_keycode: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetKeyboardControl = extern struct {
        reply_type: u8 = 1,
        global_auto_repeat: u8,
        sequence: u16,
        length: u32 = 5,
        led_mask: u32,
        key_click_percent: u8,
        bell_percent: u8,
        bell_pitch: u16,
        bell_duration: u16,
        pad0: u16 = 0,
        auto_repeats: [32]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 52);
        }
    };

    pub const GetPointerControl = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        acceleration_numerator: u16,
        acceleration_denominator: u16,
        threshold: u16,
        pad1: [18]u8 = [_]u8{0} ** 18,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetScreenSaver = extern struct {
        reply_type: u8 = 1,
        pad0: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        timeout: u16,
        interval: u16,
        prefer_blanking: u8,
        allow_exposures: u8,
        pad1: [18]u8 = [_]u8{0} ** 18,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListHosts = extern struct {
        reply_type: u8 = 1,
        mode: u8,
        sequence: u16,
        length: u32,
        hosts_len: u16,
        pad0: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetPointerMapping = extern struct {
        reply_type: u8 = 1,
        map_len: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SetPointerMapping = extern struct {
        reply_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32 = 0,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetModifierMapping = extern struct {
        reply_type: u8 = 1,
        keycodes_per_modifier: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SetModifierMapping = extern struct {
        reply_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32 = 0,
        pad0: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const KeyPress = extern struct {
        code: u8 = @intFromEnum(EventCode.KeyPress),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        same_screen: u8,
        pad0: u8 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ButtonPress = extern struct {
        code: u8 = @intFromEnum(EventCode.ButtonPress),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        same_screen: u8,
        pad0: u8 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Expose = extern struct {
        code: u8 = @intFromEnum(EventCode.Expose),
        pad0: u8 = 0,
        sequence: u16,
        window: u32,
        x: u16,
        y: u16,
        width: u16,
        height: u16,
        count: u16,
        pad1: [14]u8 = [_]u8{0} ** 14,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const KeyRelease = extern struct {
        code: u8 = @intFromEnum(EventCode.KeyRelease),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        same_screen: u8,
        pad0: u8 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ButtonRelease = extern struct {
        code: u8 = @intFromEnum(EventCode.ButtonRelease),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        same_screen: u8,
        pad0: u8 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const MotionNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.MotionNotify),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        same_screen: u8,
        pad0: u8 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const EnterNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.EnterNotify),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        mode: u8,
        same_screen_focus: u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const LeaveNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.LeaveNotify),
        detail: u8,
        sequence: u16,
        time: u32,
        root: u32,
        event: u32,
        child: u32,
        root_x: i16,
        root_y: i16,
        event_x: i16,
        event_y: i16,
        state: u16,
        mode: u8,
        same_screen_focus: u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const FocusIn = extern struct {
        code: u8 = @intFromEnum(EventCode.FocusIn),
        detail: u8,
        sequence: u16,
        event: u32,
        mode: u8,
        pad0: [23]u8 = [_]u8{0} ** 23,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const FocusOut = extern struct {
        code: u8 = @intFromEnum(EventCode.FocusOut),
        detail: u8,
        sequence: u16,
        event: u32,
        mode: u8,
        pad0: [23]u8 = [_]u8{0} ** 23,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const MapNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.MapNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        override_redirect: u8,
        pad1: [19]u8 = [_]u8{0} ** 19,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const UnmapNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.UnmapNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        from_configure: u8,
        pad1: [19]u8 = [_]u8{0} ** 19,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ConfigureNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.ConfigureNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        above_sibling: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        border_width: u16,
        override_redirect: u8,
        pad1: [5]u8 = [_]u8{0} ** 5,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const DestroyNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.DestroyNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CreateNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.CreateNotify),
        pad0: u8 = 0,
        sequence: u16,
        parent: u32,
        window: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        border_width: u16,
        override_redirect: u8,
        pad1: [9]u8 = [_]u8{0} ** 9,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const PropertyNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.PropertyNotify),
        pad0: u8 = 0,
        sequence: u16,
        window: u32,
        atom: u32,
        time: u32,
        state: u8,
        pad1: [15]u8 = [_]u8{0} ** 15,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ClientMessage = extern struct {
        code: u8 = @intFromEnum(EventCode.ClientMessage),
        format: u8,
        sequence: u16,
        window: u32,
        type: u32,
        data: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const KeymapNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.KeymapNotify),
        keys: [31]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GraphicsExposure = extern struct {
        code: u8 = @intFromEnum(EventCode.GraphicsExposure),
        pad0: u8 = 0,
        sequence: u16,
        drawable: u32,
        x: u16,
        y: u16,
        width: u16,
        height: u16,
        minor_opcode: u16,
        count: u16,
        major_opcode: u8,
        pad1: [11]u8 = [_]u8{0} ** 11,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const NoExposure = extern struct {
        code: u8 = @intFromEnum(EventCode.NoExposure),
        pad0: u8 = 0,
        sequence: u16,
        drawable: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad1: [21]u8 = [_]u8{0} ** 21,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const VisibilityNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.VisibilityNotify),
        pad0: u8 = 0,
        sequence: u16,
        window: u32,
        state: u8,
        pad1: [23]u8 = [_]u8{0} ** 23,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const MapRequest = extern struct {
        code: u8 = @intFromEnum(EventCode.MapRequest),
        pad0: u8 = 0,
        sequence: u16,
        parent: u32,
        window: u32,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ReparentNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.ReparentNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        parent: u32,
        x: i16,
        y: i16,
        override_redirect: u8,
        pad1: [11]u8 = [_]u8{0} ** 11,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ConfigureRequest = extern struct {
        code: u8 = @intFromEnum(EventCode.ConfigureRequest),
        stack_mode: u8,
        sequence: u16,
        parent: u32,
        window: u32,
        sibling: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        border_width: u16,
        value_mask: u16,
        pad0: [4]u8 = [_]u8{0} ** 4,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GravityNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.GravityNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        x: i16,
        y: i16,
        pad1: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ResizeRequest = extern struct {
        code: u8 = @intFromEnum(EventCode.ResizeRequest),
        pad0: u8 = 0,
        sequence: u16,
        window: u32,
        width: u16,
        height: u16,
        pad1: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CirculateNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.CirculateNotify),
        pad0: u8 = 0,
        sequence: u16,
        event: u32,
        window: u32,
        pad1: u32 = 0,
        place: u8,
        pad2: [15]u8 = [_]u8{0} ** 15,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CirculateRequest = extern struct {
        code: u8 = @intFromEnum(EventCode.CirculateRequest),
        pad0: u8 = 0,
        sequence: u16,
        parent: u32,
        window: u32,
        pad1: u32 = 0,
        place: u8,
        pad2: [15]u8 = [_]u8{0} ** 15,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SelectionClear = extern struct {
        code: u8 = @intFromEnum(EventCode.SelectionClear),
        pad0: u8 = 0,
        sequence: u16,
        time: u32,
        owner: u32,
        selection: u32,
        pad1: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SelectionRequest = extern struct {
        code: u8 = @intFromEnum(EventCode.SelectionRequest),
        pad0: u8 = 0,
        sequence: u16,
        time: u32,
        owner: u32,
        requestor: u32,
        selection: u32,
        target: u32,
        property: u32,
        pad1: [4]u8 = [_]u8{0} ** 4,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SelectionNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.SelectionNotify),
        pad0: u8 = 0,
        sequence: u16,
        time: u32,
        requestor: u32,
        selection: u32,
        target: u32,
        property: u32,
        pad1: [8]u8 = [_]u8{0} ** 8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ColormapNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.ColormapNotify),
        pad0: u8 = 0,
        sequence: u16,
        window: u32,
        colormap: u32,
        new: u8,
        state: u8,
        pad1: [18]u8 = [_]u8{0} ** 18,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const MappingNotify = extern struct {
        code: u8 = @intFromEnum(EventCode.MappingNotify),
        pad0: u8 = 0,
        sequence: u16,
        request: u8,
        first_keycode: u8,
        count: u8,
        pad1: [25]u8 = [_]u8{0} ** 25,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Protocol = struct {
    pub const MAGIC_BYTE_ORDER_LSB: u8 = 0x6c;
    pub const MAGIC_BYTE_ORDER_MSB: u8 = 0x42;
    pub const PROTOCOL_MAJOR_VERSION: u16 = 11;
    pub const PROTOCOL_MINOR_VERSION: u16 = 0;

    pub const SetupRequest = extern struct {
        byte_order: u8,
        pad0: u8 = 0,
        protocol_major: u16,
        protocol_minor: u16,
        auth_proto_name_len: u16,
        auth_proto_data_len: u16,
        pad1: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const SetupResponse = extern struct {
        status: u8,
        pad0: u8,
        protocol_major: u16,
        protocol_minor: u16,
        length: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };
};

test "protocol message sizes" {
    try std.testing.expectEqual(32, @sizeOf(ErrorInfo));
    try std.testing.expectEqual(32, @sizeOf(Request.CreateWindow));
    try std.testing.expectEqual(8, @sizeOf(Request.MapWindow));
    try std.testing.expectEqual(32, @sizeOf(Reply.GetGeometry));
    try std.testing.expectEqual(32, @sizeOf(Event.KeyPress));
}

test "protocol opcodes" {
    try std.testing.expectEqual(1, @intFromEnum(CoreOpcode.CreateWindow));
    try std.testing.expectEqual(127, @intFromEnum(CoreOpcode.NoOperation));
    try std.testing.expectEqual(2, @intFromEnum(EventCode.KeyPress));
}
