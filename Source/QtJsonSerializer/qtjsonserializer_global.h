#ifndef QTJSONSERIALIZER_GLOBAL_H
#define QTJSONSERIALIZER_GLOBAL_H

#include <QtCore/qglobal.h>
#include <QtCore/qhash.h>
#include <QtCore/qsize.h>
#include <QtCore/qpoint.h>
#include <QtCore/qline.h>
#include <QtCore/qrect.h>

#ifndef QT_STATIC
#  if defined(QT_BUILD_JSONSERIALIZER_LIB)
#    define Q_JSONSERIALIZER_EXPORT Q_DECL_EXPORT
#  else
#    define Q_JSONSERIALIZER_EXPORT Q_DECL_IMPORT
#  endif
#else
#  define Q_JSONSERIALIZER_EXPORT
#endif

namespace QtJsonSerializer {

//! Method to register all type converters for basic Qt types
Q_JSONSERIALIZER_EXPORT void registerTypes();

#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
#define QMetaTypeName(X) QMetaType::typeName(X)
#else
#define QMetaTypeName(X) QMetaType(X).name()
#endif

}

// Add qHash functions for Qt5 compatibility
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
inline uint qHash(const QSize &size, uint seed = 0)
{
    return qHash(size.width(), seed) ^ qHash(size.height(), seed);
}

inline uint qHash(const QSizeF &size, uint seed = 0)
{
    return qHash(size.width(), seed) ^ qHash(size.height(), seed);
}

inline uint qHash(const QPoint &point, uint seed = 0)
{
    return qHash(point.x(), seed) ^ qHash(point.y(), seed);
}

inline uint qHash(const QPointF &point, uint seed = 0)
{
    return qHash(point.x(), seed) ^ qHash(point.y(), seed);
}

inline uint qHash(const QLine &line, uint seed = 0)
{
    return qHash(line.p1(), seed) ^ qHash(line.p2(), seed);
}

inline uint qHash(const QLineF &line, uint seed = 0)
{
    return qHash(line.p1(), seed) ^ qHash(line.p2(), seed);
}

inline uint qHash(const QRect &rect, uint seed = 0)
{
    return qHash(rect.topLeft(), seed) ^ qHash(rect.size(), seed);
}

inline uint qHash(const QRectF &rect, uint seed = 0)
{
    return qHash(rect.topLeft(), seed) ^ qHash(rect.size(), seed);
}
#endif

//! @file qtjsonserializer_global.h The QtJsonSerializer library header file
#endif // QTJSONSERIALIZER_GLOBAL_H
