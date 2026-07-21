cmake_minimum_required(VERSION 3.16)
project(okular_custom_signature_plugin VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOUIC_SEARCH_PATHS ${CMAKE_CURRENT_SOURCE_DIR}/src/conf)

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets Xml PrintSupport)
find_package(KF6 REQUIRED COMPONENTS I18n Completion KIO Config)
find_package(Okular6 REQUIRED)
find_package(Poppler REQUIRED COMPONENTS Qt6)

add_definitions(-DTRANSLATION_DOMAIN="okular_poppler" -DHAVE_NEW_SIGNATURE_API=1)

set(okularGenerator_poppler_PART_SRCS
    src/generator_pdf.cpp
    src/formfields.cpp
    src/annots.cpp
    src/pdfsignatureutils.cpp
    src/pdfsettingswidget.cpp
    src/imagescaling.cpp
)

ki18n_wrap_ui(okularGenerator_poppler_PART_SRCS
    src/conf/pdfsettingswidget.ui
)

kconfig_add_kcfg_files(okularGenerator_poppler_PART_SRCS GENERATE_MOC src/conf/pdfsettings.kcfgc)

add_library(okularGenerator_poppler MODULE ${okularGenerator_poppler_PART_SRCS})

target_include_directories(okularGenerator_poppler PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src/core_internal
    /usr/include/okular
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_SOURCE_DIR}/src/conf
    ${CMAKE_CURRENT_BINARY_DIR}
)

target_link_libraries(okularGenerator_poppler
    PRIVATE
    Okular::Core
    KF6::I18n
    KF6::Completion
    KF6::KIOWidgets
    Poppler::Qt6
    Qt6::Xml
    Qt6::PrintSupport
)

install(TARGETS okularGenerator_poppler DESTINATION $ENV{HOME}/.local/lib/qt6/plugins/okular_generators)
