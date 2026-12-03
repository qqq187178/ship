statisticsHelper={
     appid=0,
     appkey="fdskafjdksafkds",
     clientErrLastSendTime=0,
     guidstep=0,
}

if G_curPlatName() =="9003001" then
    local thetmpTb={}
    thetmpTb["action"]="getChannel"
    local thecjson=G_Json.encode(thetmpTb)
    local thechannelid = G_accessCPlusFunction(thecjson)
    local mainChannelID=Split(thechannelid,"_")[1]
    
   if platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]~=nil then
        statisticsHelper.appid=platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]
    end
else
    if platCfg.platCfgAppid[G_curPlatName()]~=nil then

        statisticsHelper.appid=platCfg.platCfgAppid[G_curPlatName()]
    end
end

if G_curPlatName()=="9001001" or G_curPlatName()=="9001003" or G_curPlatName()=="0" then
    local thetmpTb={}
    thetmpTb["action"]="getChannel"
    local thecjson=G_Json.encode(thetmpTb)
    local thechannelid = G_accessCPlusFunction(thecjson)
    if thechannelid==nil or  thechannelid==""  then
        thechannelid="0_1"
    end
    statisticsHelper.channelid=thechannelid
end

-- 鸿蒙包切换平台之后，需要刷新appid
function statisticsHelper:refreshAppId()
    if G_curPlatName() =="9003001" then
        local thetmpTb={}
        thetmpTb["action"]="getChannel"
        local thecjson=G_Json.encode(thetmpTb)
        local thechannelid = G_accessCPlusFunction(thecjson)
        local mainChannelID=Split(thechannelid,"_")[1]
        
        if platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]~=nil then
            self.appid=platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]
        end
    else
        if platCfg.platCfgAppid[G_curPlatName()]~=nil then
            self.appid=platCfg.platCfgAppid[G_curPlatName()]
        end
    end
end

--新手引导统计
function statisticsHelper:tutorial(step,lastStep)
    local uid=playerVoApi:getUid()
    local guidstep=CCUserDefault:sharedUserDefault():getIntegerForKey("lastguildstep"..uid)
    if guidstep and guidstep>step then
        step=guidstep
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey("lastguildstep"..uid,step)
        CCUserDefault:sharedUserDefault():flush()
    end
    print("新手引导step统计",step)
    local url=serverCfg.statisticsUrl.."user/tutorial?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,step=step,zid=base.curZoneID,laststep=lastStep,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    if G_isToday(playerVoApi:getRegdate()) then
        HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
        G_SDKPTTracker("98",tostring(step))
        print("新手引导",G_getIsMustHttps(url)..reqStr)
    end

    if G_curPlatName() =="9001001" and G_getLoadingVersion() == 0 then--只统计9001001新用户执行静态loding图的玩家
        local url=serverCfg.statisticsUrl.."user/tutorial?uid="..base.curUid.."&appid=".."9999001".."&appkey="..self.appkey.."&step="..step.."&zid="..base.curZoneID.."&laststep="..lastStep
        HttpRequestHelper:sendAsynHttpRequest(url,"")
    end
end
--连续登录统计
function statisticsHelper:login(day)
    local url=serverCfg.statisticsUrl.."user/login?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,day=day,zid=base.curZoneID,invite=0,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")

    G_SDKPTTracker("1")
    
    if platCfg["platCfg3KwanShenji"][G_curPlatName()] then
        local loginLastTime="0"
        local loginDataKey=G_local_login_laststime..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
        local loginlastTime = CCUserDefault:sharedUserDefault():getStringForKey(loginDataKey)
        if loginlastTime~=nil and loginlastTime~="" then
            loginLastTime=loginlastTime
        end
        local updateLastTime="0"
        local updateDataKey=G_local_update_lastetime..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
        local updatelastTime = CCUserDefault:sharedUserDefault():getStringForKey(updateDataKey)
        if updatelastTime~=nil and updatelastTime~="" then
            updateLastTime=updatelastTime
        end
        local platformUserID = (base.platformUserId==nil and G_getTankUserName() or base.platformUserId);     --用户的平台ID
        --local parm="zid="..base.curZoneID.."&appid="..self.appid.."&platid="..platformUserID.."&nickname="..playerVoApi:getPlayerName().."&uid="..playerVoApi:getUid().."&stime="..base.logints.."&laststime="..loginLastTime.."&lastetime="..updateLastTime.."&deviceid="..G_getDeviceid()

        local parm={}
        parm["zid"]=base.curZoneID
        parm["appid"]=self.appid
        parm["platid"]=platformUserID
        parm["nickname"]=playerVoApi:getPlayerName()
        parm["uid"]=playerVoApi:getUid()
        parm["stime"]=base.logints
        parm["laststime"]=loginLastTime
        parm["lastetime"]=updateLastTime
        parm["deviceid"]=G_getDeviceid()

        local kafkaUrl=platCfg["platCfg3KwanShenji"][G_curPlatName()]
        if (G_curPlatName()=="9002002" or G_curPlatName()=="9002004") and tonumber(base.curZoneID)>=211 then
            kafkaUrl=platCfg["platCfg3KwanShenji"]["9001001"]
        end
        local loginUrl=kafkaUrl.."data="..G_Json.encode(parm)
        CCUserDefault:sharedUserDefault():setStringForKey(loginDataKey,tostring(base.logints))
        CCUserDefault:sharedUserDefault():flush()
        HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(loginUrl),"")
    end

    if G_curPlatName() =="9001001" and G_getLoadingVersion() == 0 then--只统计9001001新用户执行静态loding图的玩家
        local url=serverCfg.statisticsUrl.."user/login?uid="..base.curUid.."&appid=".."9999001".."&appkey="..self.appkey.."&day="..day.."&zid="..base.curZoneID.."&invite=0"
        HttpRequestHelper:sendAsynHttpRequest(url,"")
    end

    print("连续登录",G_getIsMustHttps(url)..reqStr)
end

function statisticsHelper:clientErr(msg)
    if (self.clientErrLastSendTime==0 or (base.serverTime-self.clientErrLastSendTime)>600) then --发送错误日志的最短时间间隔是10分钟
        self.clientErrLastSendTime=base.serverTime
        if self.clientErrLastSendTime==0 then
            self.clientErrLastSendTime=1
        end
        local url
        if(G_curPlatName()=="0")then
            url="http://192.168.8.213/gm_bigship/GetErrorApi/getError"
        else
            url="http://tank-gm.raygame1.com/bigship/gm_bigship/GetErrorApi/getError"
        end
        local gameName="cjjd"
        local platID
        if G_curPlatName() =="9003001" then
            local thetmpTb={}
            thetmpTb["action"]="getChannel"
            local thecjson=G_Json.encode(thetmpTb)
            local thechannelid = G_accessCPlusFunction(thecjson)
            local mainChannelID=Split(thechannelid,"_")[1]

            if platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]~=nil then
                platID=platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]
            end
        else
            if platCfg.platCfgAppid[G_curPlatName()]~=nil then
                platID=platCfg.platCfgAppid[G_curPlatName()]
            else
                platID=G_curPlatName()
            end
        end
        
        local cVersion=G_Version
        local uid=base.curUid
        local data={msg=msg,game=gameName,platid=platID,version=cVersion,uid=uid}
        Jdata=G_Json.encode(data)
       --G_sendHttpAsynRequest(G_getIsMustHttps(url),"data="..Jdata,nil,2)
        if HttpRequestHelper:shared().sendAsynHttpRequestPost==nil then
            do return end
        end
        HttpRequestHelper:shared():sendAsynHttpRequestPost(G_getIsMustHttps(url),"data="..Jdata)
        print("错误日志统计",G_getIsMustHttps(url))
    end
end

-- --前台错误日志统计
-- function statisticsHelper:clientErr(str)
--         --local url=serverCfg.statisticsUrl.."login?uid="..base.curUid.."&appid="..self.appid.."&appkey="..self.appkey.."&day="..day.."&zoneid="..base.curZoneID.."&invite=0"
--     if (self.clientErrLastSendTime==0 or (base.serverTime-self.clientErrLastSendTime)>600) then --发送错误日志的最短时间间隔是10分钟
--         self.clientErrLastSendTime=base.serverTime
--         if self.clientErrLastSendTime==0 then
--             self.clientErrLastSendTime=1
--         end
--         local url=serverCfg.clientErrLogUrl.."?a=1001&data="..G_urlEncode(str)
--         HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url),"")
--         print("错误日志统计",G_getIsMustHttps(url))
--     end
-- end

--充值统计
function statisticsHelper:recharge(orderId,amount,itemId,type)
    local url=serverCfg.statisticsUrl.."vc/request?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,zid=base.curZoneID,orderId=orderId,amount=amount,itemId=itemId,type=type,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
    print("充值统计",G_getIsMustHttps(url)..reqStr)
end
--充值成功统计
function statisticsHelper:rechargeSuccess(GoodsCount,num,itemId,orderId,amount)
    local url=serverCfg.statisticsUrl.."vc/success?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,zid=base.curZoneID,GoodsCount=GoodsCount,num=num,itemId=itemId,orderId=orderId,amount=amount,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
    print("充值成功统计",G_getIsMustHttps(url)..reqStr)
end
--购买物品统计
function statisticsHelper:buyItem(itemId,price,num,amount)
    local url=serverCfg.statisticsUrl.."item/buy?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,zid=base.curZoneID,itemId=itemId,price=price,num=num,amount=amount,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
    print("购买物品统计",G_getIsMustHttps(url)..reqStr)
end
--使用物品统计
function statisticsHelper:useItem(itemId,num)
    local url=serverCfg.statisticsUrl.."item/use?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,zid=base.curZoneID,itemId=itemId,num=num,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
    print("使用物品统计",G_getIsMustHttps(url)..reqStr)
end

--在线统计（5分钟一次）
function statisticsHelper:online(day)
    local url=serverCfg.statisticsUrl.."user/update?"
    local reqTb = {}
    reqTb["uid"]      = base.curUid
    reqTb["appid"]    = self.appid
    reqTb["appkey"]   = self.appkey
    reqTb["day"]      = day
    reqTb["zid"]      = base.curZoneID
    reqTb["invite"]   = 0
    reqTb["deviceid"] = G_getDeviceid()

    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
    G_SDKPTTracker("99")
    if G_curPlatName() =="9001001" and G_getLoadingVersion() == 0 then--只统计9001001新用户执行静态loding图的玩家
        local url=serverCfg.statisticsUrl.."user/update?uid="..base.curUid.."&appid=".."9999001".."&appkey="..self.appkey.."&day="..day.."&zid="..base.curZoneID.."&invite=0"
         HttpRequestHelper:sendAsynHttpRequest(url,"")
    end
    print("在线统计",G_getIsMustHttps(url)..reqStr)
end

--行为统计 behavior
function statisticsHelper:behaviorEvents(events,btype,num,UserEvent)
    --userEvent，params : uid,event,value,type, 4个参数
    --events={ac_guoqing_1={type=1,value=1},ac_guoqing_2={type=1,value=1}} ac_guoqing_1是eventId,type:1 表示每次+1，type=2表示按value的值增加
    local eventT=events
    local url="http://"..base.serverIp.."/gamemetrics/public/index.php/event/event?"
    local reqTb = {}
    if UserEvent then
        local params={}
        params["uid"]=base.curUid
        params["event"]=UserEvent
        params["value"]=num
        params["type"]=btype
        url="http://"..base.serverIp.."/gamemetrics/public/index.php/event/user?"
 
        reqTb["event"] = G_Json.encode(params)
    else
        reqTb["events"] = G_Json.encode(eventT)
    end
    reqTb["appid"]  = self.appid
    reqTb["appkey"] = self.appkey
    reqTb["zid"]    = base.curZoneID

    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"]= statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
    print("行为统计",G_getIsMustHttps(url)..reqStr)

end
--[[
参数说明
uid 用户id
ip  用户ip地址
sid 用户设备号
nickname  用户昵称
zid   服id
vip   vip等级
gems  金币
power  战力
logintimes  登陆，只有0和1 两个值，登陆时传1，其他非登陆调用此URL传0
reconnection  重连，只有0和1两个值 0 未重连 1重连
onlinetime   在线时间时长，每隔几分钟调一次url，此值就传几
lv   玩家等级
http://192.168.8.213/gamemetrics/public/index.php/data/online?appid=1008&&appkey=fdskafjdksafkds&&uid=1002622&&ip=127.0.0.1&&sid=22&&nickname=%E5%B1%95%E7%A4%BA&&zid=4&&vip=1&&lv=30&&gems=2000&&power=2000&&logintimes=1&&reconnection=0&&onlinetime=5
--]]
function statisticsHelper:onlineStatistics(loginT,reconnection)
    local url="http://"..base.serverIp.."/gamemetrics/public/index.php/data/online?"
    local reqTb = {}
    reqTb["appid"]    = self.appid
    reqTb["appkey"]   = self.appkey
    reqTb["uid"]      = tostring(base.curUid)
    reqTb["ip"]       = tostring(base.client_ip)
    reqTb["sid"]      = tostring(G_getDeviceid())
    reqTb["nickname"] = tostring(playerVoApi:getPlayerName())
    reqTb["zid"]      = tostring(base.curZoneID)
    reqTb["vip"]      = tostring(playerVoApi:getVipLevel())
    reqTb["gems"]     = tostring(playerVoApi:getGems())
    reqTb["power"]    = tostring(playerVoApi:getPlayerPower())
    reqTb["lv"]       = tostring(playerVoApi:getPlayerLevel())
    if loginT then
        reqTb["logintimes"] = 1
    else
        reqTb["logintimes"] = 0
    end

    if reconnection then
        reqTb["reconnection"] = 1
    else
        reqTb["reconnection"] = 0
    end


    if loginT or reconnection then
        reqTb["onlinetime"] = 0
    else
        reqTb["onlinetime"] = 1
    end



    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    print("玩家在线统计：",G_getIsMustHttps(url)..reqStr)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
end

-- 新手脚本动画统计
function statisticsHelper:scriptAction(step,lastStep)
    local uid=playerVoApi:getUid()
    local guidstep=CCUserDefault:sharedUserDefault():getIntegerForKey("lastScriptActionStep"..uid)
    if guidstep and guidstep>step then
        step=guidstep
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey("lastScriptActionStep"..uid,step)
        CCUserDefault:sharedUserDefault():flush()
    end
    print("新手脚本动画统计",step)
    local url=serverCfg.statisticsUrl.."user/scriptAction?"
    local reqTb = {uid=base.curUid,appid=self.appid,appkey=self.appkey,step=step,zid=base.curZoneID,laststep=lastStep,deviceid=G_getDeviceid()}
    if statisticsHelper.channelid ~=nil then
        reqTb["channelid"] = statisticsHelper.channelid
    end
    local reqStr = G_getEncodeStr(reqTb)
    if G_isToday(playerVoApi:getRegdate()) then
        HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url)..reqStr,"")
        -- G_SDKPTTracker("98",tostring(step))
        -- print("新手引导",G_getIsMustHttps(url)..reqStr)
    end

    if G_curPlatName() =="9001001" and G_getLoadingVersion() == 0 then--只统计9001001新用户执行静态loding图的玩家
        local url=serverCfg.statisticsUrl.."user/scriptAction?uid="..base.curUid.."&appid=".."9999001".."&appkey="..self.appkey.."&step="..step.."&zid="..base.curZoneID.."&laststep="..lastStep
        HttpRequestHelper:sendAsynHttpRequest(url,"")
    end
end



