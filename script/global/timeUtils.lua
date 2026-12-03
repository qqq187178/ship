-- 时间相关处理函数

function G_getDate(time)
    local serverZeroTime=G_getWeeTs(base.serverTime)
    local deviceHour=tonumber(os.date("%H",serverZeroTime))
    --有的地方是差半个时区，不是整时区，所以还要考虑把分钟的修正值也加上
    local deviceMinute=tonumber(os.date("%M",serverZeroTime))
    --如果服务器的零点也是本机的零点，说明本机和服务器时区一致
    if(deviceHour==0 and deviceMinute==0)then
        return os.date("*t",time)
    else
        deviceHour=deviceHour + deviceMinute/60
        local offsetTime
        --如果服务器时区加上本机和服务器的偏差过了十二区，那么服务器的日期比本机要靠前，所以加上修正值
        if(base.curTimeZone + deviceHour>12)then
            offsetTime=time + (24 - deviceHour)*3600
        --否则说明本机的日期比服务器快，要减去偏差
        else
            offsetTime=time - deviceHour*3600
        end
        return os.date("*t",offsetTime)
    end
end

function G_formatActiveDate(ts)
    local timeStr = ""
    local time = 0
    if ts and ts > 0 then
        local day = math.floor(ts / (3600 * 24))
        if day and day > 0 then
            timeStr = day.."d "
            time = ts - (day * 3600 * 24)
        else
            time = ts
        end
    end
    -- 将一位数补齐为两位数
    local function addOneNum(num)
        if num < 10 then
            return "0"..num
        else
            return num
        end
    end
    if time >= 3600 then
        timeStr = timeStr .. addOneNum(math.floor(time / 3600)) .. ":"..addOneNum(math.floor((time % 3600) / 60)) .. ":"..addOneNum(math.floor(time % 60))
    elseif time < 3600 and time >= 0 then
        timeStr = timeStr .. "00:"..addOneNum(math.floor(time / 60)) .. ":"..addOneNum(math.floor(time % 60))
    else
        timeStr = timeStr .. "00:00:00"
    end
    return timeStr
end

function G_getDataTimeStr(time, withYear,withHour)
    do return G_getDateStr(time, withYear,withHour) end
    local tab=os.date("*t",time)
  --获得time时间table，有year,month,day,hour,min,sec等元素。
  local function format(num)
    if num<10 then
      return "0" .. num
    else
      return num
    end
  end
  local date = nil
  if platCfg.platShowtime[G_curPlatName()]~=nil then
    if withHour == true then 
        date = getlocal("scheduleChapter",{format(tab.day),format(tab.month)})
        if withYear == true then
            date = getlocal("year_time",{format(tab.day),format(tab.month),tab.year})
        end
    else
        if withYear == true then
            date = getlocal("note_time",{format(tab.day),format(tab.month),tab.year,format(tab.hour),format(tab.min)})
        else
            date = getlocal("day_time",{format(tab.day),format(tab.month),format(tab.hour),format(tab.min)})
        end
    end
  else
    if withHour == true then 
        date = getlocal("scheduleChapter",{format(tab.month),format(tab.day)})
        if withYear == true then
            date = getlocal("year_time",{tab.year,format(tab.month),format(tab.day)})
        end
    else
        if withYear == true then
            date = getlocal("note_time",{tab.year,format(tab.month),format(tab.day),format(tab.hour),format(tab.min)})
        else
            date = getlocal("day_time",{format(tab.month),format(tab.day),format(tab.hour),format(tab.min)})
        end
    end
  end
  return date
end

function G_getRewardTime( time,num )
    local timer = time+num
    local rechageTime = os.date("*t",timer)
    --G_dayin(rechageTime)
    local function format( idx )
        if idx < 10 then
            return "0"..idx
        else
            return idx
        end
    end
    local data = nil
    if platCfg.platShowtime[G_curPlatName()]~=nil then
        data = getlocal("day_time",{format(rechageTime.day),format(rechageTime.month),format(rechageTime.hour),format(rechageTime.min)})
    else
        data = getlocal("day_time",{format(rechageTime.month),format(rechageTime.day),format(rechageTime.hour),format(rechageTime.min)})
    end
    
    return data
end

--G_getDataTimeStr的优化改进版，G_getDataTimeStr方法直接用了os.date，如果G_getDate这个方法没有问题的话以后就把G_getDataTimeStr方法直接改掉，这个删掉就好
function G_getDateStr(time,withYear,withHour)
    local tab=G_getDate(time)
    --获得time时间table，有year,month,day,hour,min,sec等元素。
    local function format(num)
        if num<10 then
            return "0" .. num
        else
            return num
        end
    end
    local date = nil
    if platCfg.platShowtime[G_curPlatName()]~=nil then
        if withHour == true then 
            date = getlocal("scheduleChapter",{format(tab.day),format(tab.month)})
            if withYear == true then
                date = getlocal("year_time",{format(tab.day),format(tab.month),tab.year})
            end
        else
            if withYear == true then
                date = getlocal("note_time",{format(tab.day),format(tab.month),tab.year,format(tab.hour),format(tab.min)})
            else
                date = getlocal("day_time",{format(tab.day),format(tab.month),format(tab.hour),format(tab.min)})
            end
        end
    else
        if withHour == true then 
            date = getlocal("scheduleChapter",{format(tab.month),format(tab.day)})
            if withYear == true then
                date = getlocal("year_time",{tab.year,format(tab.month),format(tab.day)})
            end
        else
            if withYear == true then
                date = getlocal("note_time",{tab.year,format(tab.month),format(tab.day),format(tab.hour),format(tab.min)})
            else
                date = getlocal("day_time",{format(tab.month),format(tab.day),format(tab.hour),format(tab.min)})
            end
        end
    end
    return date
end

--time 秒数
function GetTimeForItemStr(time)
    local timeStr = "0m0s"
    if time<3600 then
        timeStr = "("..math.floor(time/60).."m"..math.floor(time%60).."s"..")"
    elseif time>=3600 and time<(3600*24) then
        timeStr = "("..math.floor(time/3600).."h"..math.floor((time%3600)/60).."m"..math.floor(time%60).."s"..")"
    elseif time>=(3600*24) then
        timeStr = "("..math.floor(time/(3600*24)).."d"..math.floor((time%(3600*24))/3600).."h"..math.floor((time%3600)/60).."m"..math.floor(time%60).."s"..")"
    end
    return timeStr
end

--time 秒数
function GetTimeForItemStrState(time)
    local timeStr = "0m0s"
    if time<3600 then
        timeStr = math.floor(time/60).."m"..math.floor(time%60).."s"
    elseif time>=3600 and time<(3600*24) then
        timeStr = math.floor(time/3600).."h"..math.floor((time%3600)/60).."m"..math.floor(time%60).."s"
    elseif time>=(3600*24) then
        timeStr = math.floor(time/(3600*24)).."d"..math.floor((time%(3600*24))/3600).."h"..math.floor((time%3600)/60).."m"..math.floor(time%60).."s"
    end
    return timeStr
end

--time 秒数
function GetTimeStr(time)
    local timeStr = "0m0s"
    if time<3600 then
        timeStr = math.floor(time/60).."m"..math.floor(time%60).."s"
    elseif time>=3600 and time<(3600*24) then
        timeStr = math.floor(time/3600).."h"..math.floor((time%3600)/60).."m"
    elseif time>=(3600*24) then
        timeStr = math.floor(time/(3600*24)).."d"..math.floor((time%(3600*24))/3600).."h"
    end
    return timeStr
end

--只显示最小单位的时间格式
function GetTimeStrWithMinUnit(time)
    local timeStr = "0s"
    local day,hour,minute,second
    if time<3600 then
        minute = math.floor(time/60)
        second = math.floor(time%60)
        if minute > 0 and second > 0 then
            timeStr = minute.."m"..second.."s"
        elseif minute > 0 then
            timeStr = minute.."m"
        elseif second > 0 then
            timeStr = second.."s"
        end
    elseif time>=3600 and time<(3600*24) then
        hour = math.floor(time/3600)
        minute = math.floor((time%3600)/60)
        if hour > 0 and minute > 0 then
            timeStr = hour.."h"..minute.."m"
        elseif hour > 0 then
            timeStr = hour.."h"
        elseif minute > 0 then
            timeStr = minute.."m"
        end
    elseif time>=(3600*24) then
        day = math.floor(time/(3600*24))
        hour = math.floor((time%(3600*24))/3600)
        if day > 0 and hour > 0 then
            timeStr = day.."d"..hour.."h"
        elseif day > 0 then
            timeStr = day.."d"
        elseif hour > 0 then
            timeStr = hour.."h"
        end
    end
    return timeStr
end

--time 秒数
function GetTimeStrForFleetSlot(time)
    -- 将一位数补齐为两位数
    local function addOneNum(num)
        if num<10 then
            return "0"..num
        else
            return num
        end
    end
    local timeStr
    if time<3600 and time>=0 then
        timeStr = "00:"..addOneNum(math.floor(time/60))..":"..addOneNum(math.floor(time%60))
    elseif time>=3600 then
        timeStr = addOneNum(math.floor(time/3600))..":"..addOneNum(math.floor((time%3600)/60))..":"..addOneNum(math.floor(time%60))
    else
        timeStr = "00:00:00"
    end
    return timeStr
end

--time 秒数
function GetTimeStrForFleetSlot2(time)
    -- 将一位数补齐为两位数
    local function addOneNum(num)
        if num<10 then
            return "0"..num
        else
            return num
        end
    end
    local timeStr
    if time<3600 and time>=0 then
        timeStr = addOneNum(math.floor(time/60))..":"..addOneNum(math.floor(time%60))
    elseif time>=3600 then
        timeStr = addOneNum(math.floor(time/3600))..":"..addOneNum(math.floor((time%3600)/60))..":"..addOneNum(math.floor(time%60))
    else
        timeStr = "00:00"
    end
    return timeStr
end

-- 只显示小时和分钟不显示秒数
function GetTimeStrHourAndMin(time)
    -- 将一位数补齐为两位数
    local function addOneNum(num)
        if num<10 then
            return "0"..num
        else
            return num
        end
    end
    local timeStr
    if time<3600 and time>=0 then
        timeStr = "00:"..addOneNum(math.floor(time/60))
    elseif time>=3600 then
        timeStr = addOneNum(math.floor(time/3600))..":"..addOneNum(math.floor((time%3600)/60))
    else
        timeStr = "00:00"
    end
    return timeStr
end

--聊天显示时间
function G_chatTime(ts,isLocalTime)
    if ts==nil then
        ts=base.serverTime
    end
    local time = ts-G_getWeeTs(ts)
    local chour=math.floor(time/3600)
    local cm=math.floor((time%3600)/60)
    if isLocalTime==true then
        local timeTab=os.date("*t",ts)
        chour=timeTab.hour
        cm=timeTab.min
    end
    if chour>=0 and chour<10 then
        chour="0"..chour
    end
    if cm>=0 and cm<10 then
        cm="0"..cm
    end
    local tsStr=chour..":"..cm
    return tsStr
end

--获取玩家回头天数
function G_getBackDay()
    local userRegdate=playerVoApi:getRegdate()
    local today0clock=G_getWeeTs(userRegdate)
    local nowDay=math.floor((base.serverTime-today0clock)/(60*60*24))
    return tonumber(nowDay)
end

function G_getTimeStr(time,type)
    local shi = math.floor(time/3600)
    local fen = math.floor(time%3600/60)
    if(fen<10)then
        fen="0"..tostring(fen)
    end
    local miao = math.floor(time%60)
    if(miao<10)then
        miao="0"..tostring(miao)
    end
    local str =  getlocal("timeLabel",{shi,fen,miao})
    --[[]if G_getCurChoseLanguage()=="ar" then
        str =  getlocal("timeLabel",{miao,fen,shi})
    end--]]
    if type==1 then
        str =  getlocal("timeLabel2",{fen,miao})
        --[[]if G_getCurChoseLanguage()=="ar" then
          str = getlocal("timeLabel2",{miao,fen})
        end--]]
    end
    return str
end

function G_getCountdownTimeStr(time,noZero)
    local day,shi,fen,sec=0,0,0,0
    local tmpTs=time
    day = math.floor(time/(3600*24))
    tmpTs=tmpTs-(day*3600*24)
    shi = math.floor(tmpTs/3600)
    tmpTs=tmpTs-(shi*3600)
    fen = math.floor(tmpTs/60)
    tmpTs=tmpTs-(fen*60)
    sec = tmpTs

    local function formatStr(timeUnit,timeStr,type)
        -- if timeUnit>0 then
            if timeUnit<10 then
                if noZero and noZero == true then
                else
                    timeUnit="0"..tostring(timeUnit)
                end
            end
            local str=""
            if type==1 then
                str=getlocal("second_num",{timeUnit})
            elseif type==2 then
                str=getlocal("minute_num",{timeUnit})
            elseif type==3 then
                str=getlocal("hour_num",{timeUnit})
            elseif type==4 then
                str=getlocal("day_num",{timeUnit})
            end
            timeStr=timeStr..str
        -- end
        return timeStr
    end

    local timeStr=""
    if day>0 then
        timeStr=formatStr(day,timeStr,4)
        timeStr=formatStr(shi,timeStr,3)
        timeStr=formatStr(fen,timeStr,2)
        timeStr=formatStr(sec,timeStr,1)
    elseif shi>0 then
        timeStr=formatStr(shi,timeStr,3)
        timeStr=formatStr(fen,timeStr,2)
        timeStr=formatStr(sec,timeStr,1)
    elseif fen>0 then
        timeStr=formatStr(fen,timeStr,2)
        timeStr=formatStr(sec,timeStr,1)
    else
        timeStr=formatStr(sec,timeStr,1)
    end

    return timeStr
end

--根据时间戳获取当前获取当前是星期几
--return 1~7表示星期一到星期日
function G_getFormatWeekDay(ts)
    if(ts==nil)then
        ts=base.serverTime
    end
    ts=ts+1
    local oneWeek=7*86400
    local weekPassTs=ts%oneWeek + 3*86400 + base.curTimeZone*3600
    if(weekPassTs>oneWeek)then
        weekPassTs=weekPassTs - oneWeek
    end
    local week=math.ceil(weekPassTs/86400)
    return week
end

--1989年9月9日
function FormatTime1(time)
    local date = os.date("*t", time)
    local yearNum = date.year
    local monthNum = date.month
    local dayNum = date.day
    local hourNum = date.hour
    local minuteNum = date.min
    return yearNum..getlocal("time_year")..monthNum..getlocal("time_month")..dayNum..getlocal("time_day")--..hourNum..getlocal("time_hour")..minuteNum..getlocal("time_minute")
end

--xx小时xx分钟
function FormatTime2(time)
    local hourNum = math.floor(time/(60*60))
    local minuteNum = math.floor((time%(60*60))/60)
    return hourNum..getlocal("time_hour")..minuteNum..getlocal("time_minute")
end

--计算航行时间
-- gatherPartner:集结队员前往队长基地标识
function MarchTimeConsume(selfCoord,targetCoord,isHelp,gatherCaptain,islandType,troopType,gatherPartner)
    local x = math.pow( targetCoord[1] - selfCoord[1] ,2)
    local y = math.pow( targetCoord[2] - selfCoord[2] ,2 )
    local baseSec = 120 -- 基础时间
    local baseCellSec = 20  --单元格基础时间
    local techRate = 0.05
    local techLevel=technologyVoApi:getTechVoByTId(22).level
    local marchSpeed=playerCfg.marchSpeed[playerVoApi:getVipLevel()+1]
    local helpSpeed=0
    if isHelp and allianceSkillVoApi:getSkillLevel(15)>0 then
        helpSpeed=(allianceSkillCfg[15].batterValue[allianceSkillVoApi:getSkillLevel(15)]/100)
    end

    --区域战buff
    local buffValue=0
    if localWarVoApi then
        local buffType=3
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            buffValue=G_getLocalWarBuffValue(buffType)
        end
    end

    local warStatueBuff=0 --战争塑像的加成
    local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("moveSpeed")
    warStatueBuff=skillBuff.moveSpeed or 0

    if base.baseSkinSwitch2 == 1 then
        local buffValue = baseSkinVoApi:getBuffValueByKey("moveSpeed")
        if buffValue > 0 then
            warStatueBuff = warStatueBuff + buffValue
        end
    end

    if base.baseWallSwitch == 1 then
        local buffValue = baseWallVoApi:getBuffValueByKey("moveSpeed")
        if buffValue > 0 then
            warStatueBuff = warStatueBuff + buffValue
        end
        local buffValue1 = baseWallVoApi:getCurWallMoveSpeed()
        if buffValue1 > 0 then
            warStatueBuff = warStatueBuff + buffValue1
        end
    end

    -- 称号系统行军速度加成
    if roleTitleVoApi:checkOpen() == true then
        local buffValue = roleTitleVoApi:getBuffTroopSpeed()
        if buffValue > 0 then
            warStatueBuff = warStatueBuff + buffValue
        end
    end

    local buffData18 = G_findBuffData("b18")
    local addNum=0
    if buffData18 then
        addNum=buffData18.rate
    end

    local buffData22 = G_findBuffData("b22")
    local addValue=0
    if buffData22 then
        addValue=buffData22.rate
    end

    -- 异星战略加成
    local alienArmsBuff=alienArmsVoApi:getMoveSpeedAdd()

    -- 机甲核心加成（丰饶）
    local mechaCpuBuff = 0
    if troopType == 2 then
        local speedBuff = mechaTroopsVoApi:checkMechaCpuTimeBuff(troopType)
        if speedBuff then
            mechaCpuBuff = speedBuff
        end
    end

    -- 船坞w4武器技能加成
    local dockRefitBuff = dockRefitVoApi:getTroopSpeedAddBuff()

    local totalSpeed = ( 1 + addValue + techLevel * techRate*(1+addNum) +marchSpeed+helpSpeed+buffValue+warStatueBuff+alienArmsBuff+mechaCpuBuff+dockRefitBuff)

    -- 攻打异星怪兽速度提升
    if islandType == G_landType_alienMoster then
        totalSpeed = totalSpeed * alienMonsterVoApi:getConfig()["speedUpRate"]
    end

    -- 欧米伽小队行军速度加成
    if islandType == G_landType_omegaTeam then
        totalSpeed = totalSpeed * omegaTeamVoApi:getOmegaTeamCfg("speedUpRate")
    end

    -- 银龙部队行军速度加成
    if islandType == G_landType_acYlbd and acYlbdVoApi then
        totalSpeed = totalSpeed * acYlbdVoApi:getAcCfg("speedUp")
    end

    -- 机甲携带程式叠加的速度buff
    if troopType then
        local mechaId = mechaTroopsVoApi:getTempMechaId(troopType)
        if mechaId and mechaVoApi:checkPrSwitchOpen() == true then
            local mechaAddSpeed = mechaVoApi:getProAtt(mechaId, "moveSpeed") or 0
            totalSpeed = totalSpeed + mechaAddSpeed
        end
    end

    -- 卫星情报战的怪兽有个最低的行军时间 10秒
    local infoStationAddBaseTime = 0
    -- 佣兵挑战基础行军时间
    local ybtzAddBaseTime = 0

    if (islandType==G_landType_infoStation_t1 or islandType==G_landType_infoStation_t2 or islandType==G_landType_infoStation_t3 or islandType==G_landType_infoStation_t4) and gatherPartner ~= true then
        totalSpeed = totalSpeed * infoStationVoApi:getMapSpeed()
        infoStationAddBaseTime = infoStationCfg.baseTime
    end

    if (islandType == G_landType_YbtzMonster or islandType == G_landType_YbtzBoss) and gatherPartner ~= true then
        totalSpeed = totalSpeed * ybtzVoApi:getCfg("srate")
        ybtzAddBaseTime = ybtzVoApi:getCfg("basetime")
    end

    if gatherPartner == true then -- 集结队员前往队长家，10倍加速（佣兵挑战和这个一样）
        totalSpeed = totalSpeed * armyGatherVoApi:getConfig("massSpeedRate")
        infoStationAddBaseTime = infoStationCfg.baseTime
    end
    
    local sec =  ( math.sqrt(x +y ) * baseCellSec + baseSec )  /  totalSpeed
    if useItemSlotVoApi:getSlotById(13)~=nil then
        sec=sec/2
    end
    if useItemSlotVoApi:getSlotById(423)~=nil then
        sec=sec*0.4
    end

    -- 军团集结队员到队长基地时间计算
    if gatherCaptain then
        sec = fireLandVoApi:getMemberGotoCaptainTime(sec,gatherCaptain)
    end

    if infoStationAddBaseTime > 0 then
        sec = sec + infoStationAddBaseTime
    end

    if ybtzAddBaseTime > 0 then
        sec = sec + ybtzAddBaseTime
    end

    if (islandType == G_landType_acYlc_t1 or islandType == G_landType_acYlc_t2 or islandType == G_landType_acYlc_t3) and gatherPartner ~= true then
        if acYlcVoApi then
            local cfg = acYlcVoApi:getCfg()
            sec = sec/cfg.speed[1] + cfg.speed[2]
        end
    end

    if islandType == G_landType_acYlbd and acYlbdVoApi then
        sec = sec + acYlbdVoApi:getAcCfg("addTime")
    end

    return math.floor(sec)
end

--time 秒数
function GetTimeStrForFleetSlot2(time)
    -- 将一位数补齐为两位数
    local function addOneNum(num)
        if num<10 then
            return "0"..num
        else
            return num
        end
    end
    local timeStr = addOneNum(math.floor(time/60))..":"..addOneNum(math.floor(time%60))
    return timeStr
end

-- 时间格式 x天 xx:xx:xx，如果没超过一天，则显示 xx:xx:xx
function GetTimeStrForDayAndFleetSlot(time)
    if time >= (3600*24) then
        return getlocal("signDayNum",{math.floor(time/(3600*24))}).."  "..GetTimeStrForFleetSlot(time%(3600*24))
    end
    return GetTimeStrForFleetSlot(time)
end

--获取当前时间距离本月末的时间
function G_getIntervalTimeEOM()
    local eomTs = G_getEOM()
    return eomTs - base.serverTime
end

--获取本月末时间戳
function G_getEOM()
    local date = G_getDate(base.serverTime)
    local weeTs = G_getWeeTs(base.serverTime) --当天零点时间戳
    local monthDay = G_getMonthDay() --本月总天数
    return weeTs + (monthDay - date.day + 1) * 86400--本月末时间戳
end

--获取本月初时间戳
function G_getBOM()
    local date = G_getDate(base.serverTime)
    local weeTs = G_getWeeTs(base.serverTime) --当天零点时间戳
    return weeTs - (date.day - 1) * 86400
end

--获取指定月份的总天数
function G_getMonthDay(month, year)
    --获取月份对应的天数
    local daysOfNormalMonthCfg = {[1] = 31, [2] = nil, [3] = 31, [4] = 30, [5] = 31, [6] = 30, [7] = 31, [8] = 31, [9] = 30, [10] = 31, [11] = 30, [12] = 31}
    local date = G_getDate(base.serverTime)
    local year, month = (year or date.year), (month or date.month)
    if month == 2 then
        if (year % 4 == 0 and year % 100 ~= 0) or (year % 100 == 0 and year % 400 == 0) then
            return 29
        else
            return 28
        end
    else
        return daysOfNormalMonthCfg[month]
    end
end