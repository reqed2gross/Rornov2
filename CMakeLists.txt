cmake_minimum_required(VERSION 3.21)

project(Rule34App VERSION 1.0 LANGUAGES CXX)

if(POLICY CMP0135)
    cmake_policy(SET CMP0135 NEW)
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.12.1 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    Network
    Multimedia
)

qt_standard_project_setup(REQUIRES 6.12)

include(CTest)
if(BUILD_TESTING)
    find_package(Qt6 6.12.1 REQUIRED COMPONENTS Test)
endif()

set(APP_SOURCES
    src/main.cpp
    src/MediaType.h
    src/AnimationController.h
    src/AnimationController.cpp
    src/FavoritesManager.h
    src/FavoritesManager.cpp
    src/HotkeysManager.h
    src/HotkeysManager.cpp
    src/MediaCache.h
    src/MediaCache.cpp
    src/PlatformHelper.h
    src/PlatformHelper.cpp
    src/Rule34Client.h
    src/Rule34Client.cpp
    src/SearchController.h
    src/SearchController.cpp
    src/SettingsManager.h
    src/SettingsManager.cpp
    src/TextWindow.h
    src/TextWindow.cpp
    src/ThemeManager.h
    src/ThemeManager.cpp
    src/appcontroller.h
    src/appcontroller.cpp
)

set(QML_FILES
    qml/Main.qml
    qml/Dashboard.qml
    qml/WelcomeView.qml
    qml/InfoDialog.qml
    qml/LocalAuthView.qml
    qml/VideoSeekOverlay.qml
    qml/TimelineScrubPreview.qml
    qml/DesignSystem.qml
    qml/PrimaryButton.qml
    qml/SecondaryButton.qml
    qml/IconButton.qml
    qml/SearchField.qml
    qml/TextField.qml
    qml/ToggleSwitch.qml
    qml/Slider.qml
    qml/Card.qml
    qml/Tooltip.qml
    qml/ToastNotification.qml
    qml/LoadingIndicator.qml
    qml/ModalDialog.qml
    qml/SectionHeader.qml
    qml/VectorIcon.qml
)

set_source_files_properties(qml/DesignSystem.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_executable(Rule34App
    ${APP_SOURCES}
)

if(WIN32)
    set_target_properties(Rule34App PROPERTIES WIN32_EXECUTABLE TRUE)
endif()

qt_add_qml_module(Rule34App
    URI Rule34App
    VERSION 1.0
    QML_FILES ${QML_FILES}
    RESOURCES assets/Rorno.png assets/Rorno.ico
)

if(WIN32)
    target_sources(Rule34App PRIVATE assets/app.rc)
    target_include_directories(Rule34App PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/assets")
endif()

target_link_libraries(Rule34App PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Network
    Qt6::Multimedia
)

if(BUILD_TESTING)
    add_executable(RornoTests
        tests/tst_RornoCore.cpp
        src/AnimationController.cpp
        src/AnimationController.h
        src/FavoritesManager.cpp
        src/FavoritesManager.h
        src/HotkeysManager.cpp
        src/HotkeysManager.h
        src/MediaCache.cpp
        src/MediaCache.h
        src/PlatformHelper.cpp
        src/PlatformHelper.h
        src/Rule34Client.cpp
        src/Rule34Client.h
        src/SearchController.cpp
        src/SearchController.h
        src/SettingsManager.cpp
        src/ThemeManager.cpp
        src/ThemeManager.h
        src/SettingsManager.h
        src/appcontroller.cpp
        src/appcontroller.h
    )
    target_include_directories(RornoTests PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")
    target_link_libraries(RornoTests PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Network
        Qt6::Multimedia
        Qt6::Test
    )
    add_test(NAME RornoTests COMMAND RornoTests)
    set_tests_properties(RornoTests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
endif()
