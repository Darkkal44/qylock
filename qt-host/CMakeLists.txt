cmake_minimum_required(VERSION 3.21)
project(QylockThemeHost VERSION 0.2.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS
    Core Gui Qml Quick QuickWidgets Widgets Multimedia QuickControls2
)
qt_standard_project_setup()

qt_add_executable(Qylock.ThemeHost main.cpp)
target_link_libraries(Qylock.ThemeHost PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickWidgets
    Qt6::Widgets
    Qt6::Multimedia
    Qt6::QuickControls2
)

set_target_properties(Qylock.ThemeHost PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
    RUNTIME_OUTPUT_DIRECTORY_RELEASE "${CMAKE_BINARY_DIR}/bin"
)

add_custom_command(TARGET Qylock.ThemeHost POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_CURRENT_SOURCE_DIR}/qml"
        "$<TARGET_FILE_DIR:Qylock.ThemeHost>/qml"
)
