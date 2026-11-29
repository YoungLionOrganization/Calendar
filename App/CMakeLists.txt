
target_sources(${CMAKE_PROJECT_NAME} PUBLIC
    "main.cpp"
)

target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Gui
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::Quick
    Qt${QT_VERSION_MAJOR}::Qml)

if(ANDROID AND DEFINED ENV{CALENDAR_ANDROID_ICAL_ROOT})
    find_package(LibIcal REQUIRED CONFIG
        PATHS "$ENV{CALENDAR_ANDROID_ICAL_ROOT}/${ANDROID_ABI}"
        NO_DEFAULT_PATH NO_CMAKE_FIND_ROOT_PATH)
else()
    find_package(LibIcal REQUIRED)
endif()
add_library(CalendarStorage STATIC EventDatabase.cpp EventDatabase.h CalendarFiles.cpp)
target_include_directories(CalendarStorage PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(CalendarStorage PUBLIC Qt6::Core Qt6::Sql PRIVATE ical)
if(WIN32)
    get_target_property(ical_library_type ical TYPE)
    if(ical_library_type STREQUAL "STATIC_LIBRARY")
        target_compile_definitions(CalendarStorage PRIVATE LIBICAL_ICAL_STATIC_DEFINE)
    endif()
endif()
target_link_libraries(${PROJECT_NAME} PRIVATE CalendarStorage)

target_sources(${PROJECT_NAME} PRIVATE DesktopSession.cpp DesktopSession.h)
target_sources(${PROJECT_NAME} PRIVATE CalendarWorker.cpp CalendarWorker.h)
if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND NOT ANDROID)
    find_package(Qt6 REQUIRED COMPONENTS DBus)
    target_link_libraries(${PROJECT_NAME} PRIVATE Qt6::DBus)
    target_compile_definitions(${PROJECT_NAME} PRIVATE YOUNGLION_DESKTOP_DBUS)
endif()
