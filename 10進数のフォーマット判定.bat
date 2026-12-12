@echo off
setlocal disabledelayedexpansion

rem --- テスト用の値 ---
set "val1=00000000002147483647"
set "val11=+000000000000000002147483647"
set "val2=2147483648"
set "val3=-2147483648"
set "val4=-2147483649"
set "val5=999999999999"
set "val6=0000000000000000000000"
set "val7=0"
set "val8= 0      "
set "val9= 07777             "
set "val10=-2147 483648"
set "val12=       -123   "
set "val13=       - 123   "
set "val14=- 123   "
set "val15=7abcd"
set "val16=7 abcd"
set "val17= 7 abcd "

set rtncode=0

call :Test val1
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val11
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val2
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val3
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val4
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val5
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val6
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val7
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val8
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val9
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val10
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val12
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val13
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val14
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val15
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val16
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

call :Test val17
if NOT "%errorlevel%"=="0" set rtncode=!errorlevel!

exit /b %rtncode%




@REM
@REM
@REM **********************************************************
@REM * 使い方 : 
@REM **********************************************************
@REM 
@REM
:Test
call :IsDecimal %1 res
if NOT "%errorlevel%"=="0" (
    call echo [%1=%%%1%%] : NG（範囲外または10進数ではない）
    echo.
    exit /b 9999
)

call echo [%1=%%%1%%] : OK（正規化後=%res%）

set /a Num10=-2147483647-1
if "%res%"=="%Num10%" (
    @REM
) else (
    set /a Num10=%res%
)

echo      数値に変換した値=%Num10%
echo.

exit /b 0





rem ==========================================
rem 機能 : 
rem   判定したい変数の内容の
rem   10進数判定 ＆ 数値正規化 ＆ 32bit範囲チェック
rem　 (変数の内容の前後にスペースが複数個存在していてもOK)
rem
rem 指定する引数の内容 : 
rem   引数1: 判定したい変数の「名前」（例: val1）
rem   引数2: 正規化した数値を受け取る変数名（省略可）
rem
rem 戻り値:
rem   errorlevel 0=有効な32bit整数 / 1=それ以外
rem ==========================================
:IsDecimal
if "%~1"=="" exit /b 1
if not defined %~1 exit /b 1

setlocal disabledelayedexpansion

for /f "tokens=1* delims==" %%A in ('set %~1') do (
    @REM  「set 環境変数」‥‥‥環境変数の内容を確認するコマンド
    if /i "%%A"=="%~1" set "raw=%%B"
)
@REM  echo.

echo "%raw%" | findstr "!" >nul
if not errorlevel 1 (
    endlocal
    exit /b 1
)

@REM  echo.

setlocal enabledelayedexpansion
set "is_valid=0"
echo #!raw!#| findstr /r /c:"^# *[0-9][0-9]* *#$" >nul && set "is_valid=1"
@REM  echo 1 is_valid=%is_valid%

echo #!raw!#| findstr /r /c:"^# *-[0-9][0-9]* *#$" >nul && set "is_valid=1"
@REM  echo 2 is_valid=%is_valid%

echo #!raw!#| findstr /r /c:"^# *+[0-9][0-9]* *#$" >nul && set "is_valid=1"
@REM  echo 3 is_valid=%is_valid%

if "!is_valid!"=="0" (
    endlocal & endlocal
    exit /b 1
)


@REM  ***************************************************
@REM  ***      raw の前後のスペースをトリミングする      ***
@REM  ***************************************************

@REM  echo 前半のスペースをトリミング前のraw="%raw%"
for /f "tokens=* delims= " %%A in ("!raw!") do set "raw=%%A"
@REM  echo 前半のスペースをトリミング後のraw="!raw!"

:trim_right
if defined raw if "!raw:~-1!"==" " (
  set "raw=!raw:~0,-1!"
  goto :trim_right
)
@REM  echo 前後のスペースをトリミング後のraw="!raw!"



rem 先頭のゼロ除去処理
set "num=!raw!"
set "sign="

if "!num:~0,1!"=="-" (
    set "sign=-"
    set "num=!num:~1!"
) else if "!num:~0,1!"=="+" (
    set "sign=+"
    set "num=!num:~1!"
)

@REM  文字列の先頭に続く 0（ゼロ）を削除する。
for /f "tokens=* delims=0" %%A in ("!num!") do set "num=%%A"

if "!num!"=="" (
    set "num=0"
    set "sign="
)

rem --- 32ビット整数（-2147483648 ～ 2147483647）の範囲チェック ---
rem 10桁目（インデックス9）が存在しなければ9桁以下なので無条件OK
if not "!num:~9,1!"=="" (
    rem 11桁目（インデックス10）が存在すれば無条件NG
    if not "!num:~10,1!"=="" (
        endlocal & endlocal
        exit /b 1
    )
    rem ちょうど10桁の場合は「文字列比較」で上限を判定（数値比較だとオーバーフローするため）
    if "!sign!"=="-" (
        if "!num!" gtr "2147483648" (
            endlocal & endlocal
            exit /b 1
        )
    ) else (
        if "!num!" gtr "2147483647" (
            endlocal & endlocal
            exit /b 1
        )
    )
)

rem 符号と数値を結合して結果を返す
set "final=!sign!!num!"
for /f "delims=" %%R in ("!final!") do (
    endlocal & endlocal
    if not "%~2"=="" set "%~2=%%R"
)
exit /b 0
