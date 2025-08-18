#ifndef QTJSONSERIALIZER_STDCHRONODURATIONCONVERTER_P_H
#define QTJSONSERIALIZER_STDCHRONODURATIONCONVERTER_P_H

#include "QtJsonSerializer/qtjsonserializer_global.h"
#include "QtJsonSerializer/typeconverter.h"
#include "QtJsonSerializer/exception.h"

#include <chrono>
#include "nonstd/variant.hpp"

namespace QtJsonSerializer::TypeConverters {

class Q_JSONSERIALIZER_EXPORT StdChronoDurationConverter : public TypeConverter
{
public:
	QT_JSONSERIALIZER_TYPECONVERTER_NAME(StdChronoDurationConverter)
	bool canConvert(int metaTypeId) const override;
	QList<QCborTag> allowedCborTags(int metaTypeId) const override;
	QList<QCborValue::Type> allowedCborTypes(int metaTypeId, QCborTag tag) const override;
	int guessType(QCborTag tag, QCborValue::Type dataType) const override;
	QCborValue serialize(int propertyType, const QVariant &value) const override;
	QVariant deserializeCbor(int propertyType, const QCborValue &value, QObject *parent) const override;

private:
	using MetaDuration = nonstd::variant<std::chrono::nanoseconds,
									  std::chrono::microseconds,
									  std::chrono::milliseconds,
									  std::chrono::seconds,
									  std::chrono::minutes,
									  std::chrono::hours>;

	QCborTag tagForType(int metaTypeId) const;
	MetaDuration parseValue(int propertyType, const QCborValue &value, const SerializationHelper *localHelper) const;

	template <typename TDuration>
	TDuration create(const QCborValue &value) const {
		return TDuration{static_cast<typename TDuration::rep>((value.isTag() ? value.taggedValue() : value).toInteger())};
	}

	template <typename TDuration>
	TDuration cast(const MetaDuration &duration) const {
		return nonstd::visit([](const auto &dur) {
			if (std::is_convertible<std::decay_t<decltype(dur)>, TDuration>::value)
				return std::chrono::duration_cast<TDuration>(dur);
			else {
				throw DeserializationException{QByteArray{"Unable to upcast from deserialized "} +
													QMetaTypeName(qMetaTypeId<std::decay_t<decltype(dur)>>()) +
													QByteArray{" to the requested "} +
													QMetaTypeName(qMetaTypeId<TDuration>())};
			}
		}, duration);
	}
};

}

#endif // QTJSONSERIALIZER_STDCHRONODURATIONCONVERTER_P_H
