
#    Compilation instructions:
#    https://flow5.tech/docs/flow5_doc/Source/Compilation.html


TEMPLATE = subdirs


SUBDIRS = \
    XFoil-lib \
    flow5-lib \
    flow5-io-lib \
    flow5-app \


# Make the build order explicit so that the application is linked only
# after the internal libraries have been built, including with make -j.
flow5-lib.depends    = XFoil-lib
flow5-io-lib.depends = flow5-lib
flow5-app.depends    = flow5-io-lib


TRANSLATIONS = meta/translations/flow5_zh_CN.ts \
               meta/translations/flow5_fr_FR.ts \

DISTFILES += \
                LICENSE \
                README.md