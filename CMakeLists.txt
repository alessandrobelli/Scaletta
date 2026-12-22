cmake_minimum_required(VERSION 3.21)
project(scaletta VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

# Widgets and PrintSupport are for the system print dialog, which is why the
# app runs a QApplication rather than a QGuiApplication.
find_package(Qt6 REQUIRED COMPONENTS
  Core Gui Concurrent Network Widgets PrintSupport Qml Quick QuickControls2 Test GuiPrivate)
# The desktop portal (file dialogs, light or dark, text size) is reached
# over D-Bus on Linux; elsewhere the system's own dialogs and settings are
# asked through Qt.
# SCALETTA_NO_DBUS builds the Windows paths on Linux, to try them here.
option(SCALETTA_NO_DBUS "Build without the desktop portal, as on Windows" OFF)
if(UNIX AND NOT APPLE AND NOT SCALETTA_NO_DBUS)
  set(SCALETTA_DBUS ON)
  find_package(Qt6 REQUIRED COMPONENTS DBus)
endif()

# Everything but main.cpp, shared by the app and the tests, so each source
# compiles once and a new file in src/ needs no line here.
file(GLOB omawrite_sources CONFIGURE_DEPENDS src/*.cpp src/*.h)
list(REMOVE_ITEM omawrite_sources ${CMAKE_SOURCE_DIR}/src/main.cpp)
add_library(omawrite_core STATIC ${omawrite_sources})
target_include_directories(omawrite_core PUBLIC src)
target_link_libraries(omawrite_core PUBLIC
  Qt6::Core Qt6::Gui Qt6::Concurrent Qt6::Network Qt6::Widgets Qt6::PrintSupport
  Qt6::Qml Qt6::Quick Qt6::QuickControls2)
if(SCALETTA_DBUS)
  target_link_libraries(omawrite_core PUBLIC Qt6::DBus)
  target_compile_definitions(omawrite_core PUBLIC SCALETTA_DBUS)
endif()
if(MSVC)
  # Sources are UTF-8; the "…" and “quotes” in them must stay that way.
  target_compile_options(omawrite_core PUBLIC /W3 /utf-8 /permissive-)
else()
  target_compile_options(omawrite_core PUBLIC -Wall -Wextra)
endif()

add_executable(scaletta src/main.cpp src/resources.qrc)
# A window, not a console program: on Windows no terminal opens beside it.
set_target_properties(scaletta PROPERTIES WIN32_EXECUTABLE TRUE)
# The one place the version is said; the app shows it in Settings.
target_compile_definitions(scaletta PRIVATE SCALETTA_VERSION="${PROJECT_VERSION}")
target_link_libraries(scaletta PRIVATE omawrite_core)

# The tests read the QML they drive straight from src/.
enable_testing()
add_executable(omawrite_tests tests/omawrite_tests.cpp)
target_link_libraries(omawrite_tests PRIVATE omawrite_core Qt6::Test Qt6::GuiPrivate)
add_test(NAME omawrite_tests COMMAND omawrite_tests)
# An empty platform theme keeps tests independent of the host desktop theme.
# No session bus keeps them off the desktop of whoever runs them: a save or
# open dialog asked of the real bus would open on that person's screen.
set_tests_properties(omawrite_tests PROPERTIES
  ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_PLATFORMTHEME=;DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent")

add_executable(project_tests tests/project_tests.cpp)
target_link_libraries(project_tests PRIVATE omawrite_core Qt6::Test)
add_test(NAME project_tests COMMAND project_tests)
set_tests_properties(project_tests PROPERTIES
  ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_PLATFORMTHEME=;DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent")

add_executable(piece_tests tests/piece_tests.cpp)
target_link_libraries(piece_tests PRIVATE omawrite_core Qt6::Test)
add_test(NAME piece_tests COMMAND piece_tests)
set_tests_properties(piece_tests PROPERTIES
  ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_PLATFORMTHEME=;DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent")

# Cases from an adversarial review of everything that rewrites the writer's
# files: each one is a way a note was once lost or changed without asking.
# project_safety_tests makes pipes, symbolic links and unreadable files the
# POSIX way, so it is built where those exist.
set(safety_suites piece_safety_tests)
if(UNIX)
  list(PREPEND safety_suites project_safety_tests)
endif()
foreach(suite ${safety_suites})
  add_executable(${suite} tests/${suite}.cpp)
  target_link_libraries(${suite} PRIVATE omawrite_core Qt6::Test)
  add_test(NAME ${suite} COMMAND ${suite})
  set_tests_properties(${suite} PROPERTIES TIMEOUT 120
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_PLATFORMTHEME=;DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent")
endforeach()
