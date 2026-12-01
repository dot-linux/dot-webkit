include(GNUInstallDirs)
include(Headers.cmake)
include(Platform/Curl.cmake)
include(Platform/Skia.cmake)
include(ModernMediaControlsGResources.cmake)

if (ENABLE_PDFJS)
    include(PdfJSGResources.cmake)
endif ()

# The network cache keeps its data in GLib buffers instead of the curl backend's.
list(REMOVE_ITEM WebKit_SOURCES
    NetworkProcess/cache/NetworkCacheDataCurl.cpp
    NetworkProcess/cache/NetworkCacheIOChannelCurl.cpp
)

set(WebKit_OUTPUT_NAME dot-webkit)
set(WebProcess_OUTPUT_NAME DotWebProcess)
set(NetworkProcess_OUTPUT_NAME DotNetworkProcess)

add_definitions(-DLIBDIR="${LIB_INSTALL_DIR}")
add_definitions(-DPKGLIBEXECDIR="${LIBEXEC_INSTALL_DIR}")
add_definitions(-DDATADIR="${CMAKE_INSTALL_FULL_DATADIR}")

list(APPEND WebProcess_SOURCES
    WebProcess/EntryPoint/unix/WebProcessMain.cpp
)
list(APPEND WebProcess_INCLUDE_DIRECTORIES ${WebKit_PRIVATE_INCLUDE_DIRECTORIES})

list(APPEND NetworkProcess_SOURCES
    NetworkProcess/EntryPoint/unix/NetworkProcessMain.cpp
)
list(APPEND NetworkProcess_INCLUDE_DIRECTORIES ${WebKit_PRIVATE_INCLUDE_DIRECTORIES})

list(APPEND WebKit_UNIFIED_SOURCE_LIST_FILES
    "SourcesDot.txt"
)

list(APPEND WebKit_SOURCES
    Shared/dot/NativeWebEventsDot.cpp

    UIProcess/API/C/dot/WKContextSandbox.cpp
    UIProcess/API/C/dot/WKDisplaySync.cpp
    UIProcess/API/C/dot/WKDownloadDelegate.cpp
    UIProcess/API/C/dot/WKHTTPHeaders.cpp
    UIProcess/API/C/dot/WKMainRunLoop.cpp
    UIProcess/API/C/dot/WKPagePDF.cpp
    UIProcess/API/C/dot/WKScreens.cpp
    UIProcess/API/C/dot/WKSpellChecker.cpp
    UIProcess/API/C/dot/WKURLSchemeHandler.cpp
    UIProcess/API/C/dot/WKView.cpp
    UIProcess/API/C/dot/WKWebsiteDataRecords.cpp

    UIProcess/API/C/playstation/WKRunLoop.cpp

    UIProcess/dot/AcceleratedBackingStore.cpp
    UIProcess/dot/DotWebView.cpp
    UIProcess/dot/DisplayVBlankMonitorDot.cpp
    UIProcess/dot/WebContextMenuProxyDot.cpp
    UIProcess/dot/WebPopupMenuProxyDot.cpp
    UIProcess/dot/PageClientImpl.cpp

    UIProcess/WebsiteData/dot/WebsiteDataStoreDot.cpp
)

list(APPEND WebKit_DERIVED_SOURCES
    ${WebKit_DERIVED_SOURCES_DIR}/ModernMediaControlsGResourceBundle.c
    ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.c
)

WEBKIT_BUILD_MODERN_MEDIA_CONTROLS_GRESOURCES(${WebKit_DERIVED_SOURCES_DIR})

if (ENABLE_PDFJS)
    list(APPEND WebKit_DERIVED_SOURCES
        ${WebKit_DERIVED_SOURCES_DIR}/PdfJSGResourceBundle.c
        ${WebKit_DERIVED_SOURCES_DIR}/PdfJSGResourceBundleExtras.c
    )

    WEBKIT_BUILD_PDFJS_GRESOURCES(${WebKit_DERIVED_SOURCES_DIR})
endif ()

set(WebKitResources "")
list(APPEND WebKitResources
  "        <file alias='images/missingImage@2x'>missingImage@2x.png</file>\n"
  "        <file alias='images/missingImage@3x'>missingImage@3x.png</file>\n"
  "        <file alias='images/missingImage'>missingImage.png</file>\n"
  "        <file alias='images/panIcon'>panIcon.png</file>\n"
  "        <file alias='images/textAreaResizeCorner@2x'>textAreaResizeCorner@2x.png</file>\n"
  "        <file alias='images/textAreaResizeCorner'>textAreaResizeCorner.png</file>\n"
)

if (ENABLE_WEB_AUDIO)
    list(APPEND WebKitResources
        "        <file alias=\"audio/Composite\">Composite.wav</file>\n"
    )
endif ()

# WebCore looks its images and audio up under WPE's resource path.
file(WRITE ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.xml
    "<?xml version=1.0 encoding=UTF-8?>\n"
    "<gresources>\n"
    "    <gresource prefix=\"/org/webkitwpe/resources\">\n"
    ${WebKitResources}
    "    </gresource>\n"
    "</gresources>\n"
)

GLIB_COMPILE_RESOURCES(
    OUTPUT        ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.c
    SOURCE_XML    ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.xml
    RESOURCE_DIRS ${CMAKE_SOURCE_DIR}/Source/WebCore/Resources
                  ${CMAKE_SOURCE_DIR}/Source/WebCore/platform/audio/resources
)

list(APPEND WebKit_SERIALIZATION_IN_FILES
    Shared/glib/AvailableInputDevices.serialization.in
    Shared/glib/DMABufBufferAttributes.serialization.in
    Shared/glib/InputMethodState.serialization.in
    Shared/glib/RenderProcessInfo.serialization.in
    Shared/glib/RendererBufferFormat.serialization.in
    Shared/glib/RendererBufferTransportMode.serialization.in
    Shared/glib/SelectionData.serialization.in
    Shared/glib/SystemSettings.serialization.in
)

if (USE_GBM)
    list(APPEND WebKit_SERIALIZATION_IN_FILES
        Shared/gbm/DRMDevice.serialization.in
    )
endif ()

list(APPEND WebKit_MESSAGES_IN_FILES
    UIProcess/glib/AcceleratedBackingStore

    WebProcess/WebPage/CoordinatedGraphics/AcceleratedSurface

    WebProcess/glib/SystemSettingsManager
)

list(APPEND WebKit_PRIVATE_INCLUDE_DIRECTORIES
    "${WEBKIT_DIR}/Platform/IPC/unix"
    "${WEBKIT_DIR}/Platform/classifier"
    "${WEBKIT_DIR}/Platform/generic"
    "${WEBKIT_DIR}/Shared/API/c/dot"
    "${WEBKIT_DIR}/Shared/dot"
    "${WEBKIT_DIR}/Shared/glib"
    "${WEBKIT_DIR}/UIProcess/API/C/dot"
    "${WEBKIT_DIR}/UIProcess/API/C/glib"
    "${WEBKIT_DIR}/UIProcess/API/C/playstation"
    "${WEBKIT_DIR}/UIProcess/CoordinatedGraphics"
    "${WEBKIT_DIR}/UIProcess/Launcher/glib"
    "${WEBKIT_DIR}/UIProcess/dot"
    "${WEBKIT_DIR}/UIProcess/glib"
    "${WEBKIT_DIR}/UIProcess/linux"
    "${WEBKIT_DIR}/WebProcess/WebPage/CoordinatedGraphics"
    "${WEBKIT_DIR}/WebProcess/WebPage/glib"
    "${WEBKIT_DIR}/WebProcess/glib"
)

list(APPEND WebKit_PUBLIC_FRAMEWORK_HEADERS
    Shared/API/c/dot/WKBaseDot.h
    Shared/API/c/dot/WKEventDot.h

    UIProcess/API/C/dot/WKContentWorld.h
    UIProcess/API/C/dot/WKContextSandbox.h
    UIProcess/API/C/dot/WKDisplaySync.h
    UIProcess/API/C/dot/WKDownloadDelegate.h
    UIProcess/API/C/dot/WKHTTPHeaders.h
    UIProcess/API/C/dot/WKMainRunLoop.h
    UIProcess/API/C/dot/WKPagePDF.h
    UIProcess/API/C/dot/WKPasteboard.h
    UIProcess/API/C/dot/WKScreens.h
    UIProcess/API/C/dot/WKSpellChecker.h
    UIProcess/API/C/dot/WKURLSchemeHandler.h
    UIProcess/API/C/dot/WKView.h
    UIProcess/API/C/dot/WKViewClient.h
    UIProcess/API/C/dot/WKWebsiteDataRecords.h

    UIProcess/API/C/playstation/WKRunLoop.h
)

list(APPEND WebKit_LIBRARIES
    GLib::GioUnix
    GLib::Module
    XkbCommon::XkbCommon
)

if (USE_GBM)
    list(APPEND WebKit_LIBRARIES GBM::GBM)
endif ()

if (ENABLE_BUBBLEWRAP_SANDBOX)
    list(APPEND WebKit_LIBRARIES Libseccomp::Libseccomp)
endif ()

if (USE_GSTREAMER)
    list(APPEND WebKit_SYSTEM_INCLUDE_DIRECTORIES
        ${GSTREAMER_INCLUDE_DIRS}
        ${GSTREAMER_AUDIO_INCLUDE_DIRS}
        ${GSTREAMER_PBUTILS_INCLUDE_DIRS}
        ${GSTREAMER_VIDEO_INCLUDE_DIRS}
    )
    list(APPEND WebKit_LIBRARIES
        ${GSTREAMER_LIBRARIES}
    )
endif ()

configure_file(dot-webkit.pc.in ${CMAKE_BINARY_DIR}/dot-webkit.pc @ONLY)
install(FILES "${CMAKE_BINARY_DIR}/dot-webkit.pc"
    DESTINATION "${LIB_INSTALL_DIR}/pkgconfig"
)

install(DIRECTORY "${WebKit_FRAMEWORK_HEADERS_DIR}/WebKit"
    DESTINATION "${CMAKE_INSTALL_FULL_INCLUDEDIR}/dot-webkit"
    FILES_MATCHING PATTERN "*.h"
)
install(DIRECTORY "${JavaScriptCore_FRAMEWORK_HEADERS_DIR}/JavaScriptCore"
    DESTINATION "${CMAKE_INSTALL_FULL_INCLUDEDIR}/dot-webkit"
    FILES_MATCHING PATTERN "*.h"
)
