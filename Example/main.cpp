#include <QApplication>
#include "qobjecttester.h"
#include "QtJsonSerializer/jsonserializer.h"

int main(int argc, char *argv[]) {
    qDebug() << "main";
	QtJsonSerializer::registerTypes();
	qDebug() << "main2";

    auto tester = new QObjectTester();
    tester->stringProperty = "test";
    tester->simpleList = { 1, 2, 3 };
    tester->simpleMap = {
        {"pi", 3.14},
        {"e", 2.71}
    };
    tester->simpleByteArray = QString("123321").toLocal8Bit();
    // tester->childObject = new QObjectTester(tester);
    auto serializer = new QtJsonSerializer::JsonSerializer();
    auto json = serializer->serialize(tester);
    qDebug() << json;
    qDebug() << "simpleByteArray: " << QString::fromLocal8Bit(tester->simpleByteArray);
    delete tester;

    TestStruct testStruct;
    testStruct.a = 1;
    testStruct.b = true;
    testStruct.c[0] = 1;
    testStruct.c[1] = 2;
    testStruct.c[2] = 3;
    testStruct.c[3] = 4;
    testStruct.c[4] = 5;
    testStruct.c[5] = 6;
    testStruct.c[6] = 7;
    testStruct.c[7] = 8;
    testStruct.c[8] = 9;
    testStruct.c[9] = 10;
    auto json2 = serializer->serialize(testStruct);
    qDebug() << json2;

    
    return 0;
}
