@echo off
call "%BUILD_PREFIX%\Library\bin\run_autotools_clang_conda_build.bat"
exit /b %ERRORLEVEL%
