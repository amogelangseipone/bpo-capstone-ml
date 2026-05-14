@echo off
setlocal enabledelayedexpansion


:: Change directory to project root

cd /d "%~dp0.." || exit /b 1


:: Activate Conda environment 

call "C:\Users\CX65\AppData\Local\miniconda3\condabin\activate.bat" bpo_capstone

if errorlevel 1 (
    echo ERROR: Failed to activate Conda environment
    exit /b 1
)


:: Run date

set RUN_DATE=%1
if "%RUN_DATE%"=="" (
    for /f %%i in ('python -c "from datetime import date; print(date.today().isoformat())"') do set RUN_DATE=%%i
)

:: Output + logging

mkdir data\output\executed 2>nul
set LOG=data\output\pipeline_run_log.txt

echo ======================================================================= >> "%LOG%"
echo Pipeline start: %RUN_DATE% %TIME% >> "%LOG%"
echo Working directory: %CD% >> "%LOG%"

:: Notebook execution order 


for %%f in (
    "notebooks\01_extract_api.ipynb"
    "notebooks\02_extract_flat_files.ipynb"
    "notebooks\03_transform_interactions.ipynb"
    "notebooks\04_transform_workforce.ipynb"
    "notebooks\05_load_warehouse.ipynb"
    "notebooks\06_quality_checks.ipynb"
    "notebooks\07_ml_agent_attrition_risk.ipynb"
) do (
    echo Running %%~nxf >> "%LOG%"
    set START_TIME=!TIME!

    if not exist "%%f" (
        echo ERROR: Notebook not found - %%f >> "%LOG%"
        exit /b 1
    )

    python -m papermill^
      "%%f" ^
      "%CD%\data\output\executed\%%~nf_%RUN_DATE%.ipynb" ^
      -p run_date %RUN_DATE% >> "%LOG%" 2>&1

    if errorlevel 1 (
        echo FAILED: %%~nxf Start=!START_TIME! End=!TIME! >> "%LOG%"
        exit /b 1
    )

    echo PASSED: %%~nxf Start=!START_TIME! End=!TIME! >> "%LOG%"
)

echo Pipeline end: %RUN_DATE% %TIME% >> "%LOG%"
exit /b 0
