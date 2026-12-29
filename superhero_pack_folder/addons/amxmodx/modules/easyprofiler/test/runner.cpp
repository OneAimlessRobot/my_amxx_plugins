/* Generated file, do not edit */

#ifndef CXXTEST_RUNNING
#define CXXTEST_RUNNING
#endif

#define _CXXTEST_HAVE_STD
#include <cxxtest/TestListener.h>
#include <cxxtest/TestTracker.h>
#include <cxxtest/TestRunner.h>
#include <cxxtest/RealDescriptions.h>
#include <cxxtest/TestMain.h>
#include <cxxtest/ErrorPrinter.h>

int main( int argc, char *argv[] ) {
 int status;
    CxxTest::ErrorPrinter tmp;
    CxxTest::RealWorldDescription::_worldName = "cxxtest";
    status = CxxTest::Main< CxxTest::ErrorPrinter >( tmp, argc, argv );
    return status;
}
bool suite_TestEasyProfiler_init = false;
#include "test_easyprofiler.h"

static TestEasyProfiler suite_TestEasyProfiler;

static CxxTest::List Tests_TestEasyProfiler = { 0, 0 };
CxxTest::StaticSuiteDescription suiteDescription_TestEasyProfiler( "/home/addysmagic/all_Half-Life_Backup_Locations/test_folder_half_life/Half-Life/cstrike/addons/amxmodx/modules/easyprofiler/test/test_easyprofiler.h", 39, "TestEasyProfiler", suite_TestEasyProfiler, Tests_TestEasyProfiler );

static class TestDescription_suite_TestEasyProfiler_testEasyProfiler : public CxxTest::RealTestDescription {
public:
 TestDescription_suite_TestEasyProfiler_testEasyProfiler() : CxxTest::RealTestDescription( Tests_TestEasyProfiler, suiteDescription_TestEasyProfiler, 42, "testEasyProfiler" ) {}
 void runTest() { suite_TestEasyProfiler.testEasyProfiler(); }
} testDescription_suite_TestEasyProfiler_testEasyProfiler;

#include "test_profilerframe.h"

static TestProfilerFrame suite_TestProfilerFrame;

static CxxTest::List Tests_TestProfilerFrame = { 0, 0 };
CxxTest::StaticSuiteDescription suiteDescription_TestProfilerFrame( "/home/addysmagic/all_Half-Life_Backup_Locations/test_folder_half_life/Half-Life/cstrike/addons/amxmodx/modules/easyprofiler/test/test_profilerframe.h", 40, "TestProfilerFrame", suite_TestProfilerFrame, Tests_TestProfilerFrame );

static class TestDescription_suite_TestProfilerFrame_testFrameTime : public CxxTest::RealTestDescription {
public:
 TestDescription_suite_TestProfilerFrame_testFrameTime() : CxxTest::RealTestDescription( Tests_TestProfilerFrame, suiteDescription_TestProfilerFrame, 43, "testFrameTime" ) {}
 void runTest() { suite_TestProfilerFrame.testFrameTime(); }
} testDescription_suite_TestProfilerFrame_testFrameTime;

#include <cxxtest/Root.cpp>
const char* CxxTest::RealWorldDescription::_worldName = "cxxtest";
