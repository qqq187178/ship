socketHelper={
    requestID=0,
    requestArr={},
    isSending=false,
}

--取消所有队列
function socketHelper:cancleAllWaitQueue()
    for k,v in pairs(self.requestArr) do
        v=nil
    end
    self.requestArr=nil
    self.requestArr={}
    self.isSending=false
    if newGuidMgr and newGuidMgr:isNewGuiding() == true then
        newGuidMgr.waitFight = nil
        local checkPointVo=checkPointVoApi:getCheckPointVoBySid(1)
        if checkPointVo.chapterTab==nil or SizeOfTable(checkPointVo.chapterTab)==0 or (checkPointVo.chapterTab[1].starNum==0) then
            if storyScene.storyDialog then
                local checkPointTab = storyScene.storyDialog:getCheckPointTab()
                if checkPointTab then
                    local storyMap = checkPointTab:getStoryMap()
                    if storyMap then
                        storyMap:getDataByType()
                    end
                end
            end
        end  
    end
end

function socketHelper:dispose()

    self.requestID=0
    for k,v in pairs(self.requestArr) do
        v=nil
    end
    self.requestArr={}
    self.isSending=false
end

function socketHelper:receivedErr()
              self.requestArr[1]=nil
              local waitRequest={}
              for k,v in pairs(self.requestArr) do
                    if v~=nil then
                        table.insert(waitRequest,v)
                    end
              end
              self.requestArr=nil
              self.requestArr=waitRequest
              self.isSending=false
              self:realSendRequest()

end

function socketHelper:receivedResponse(cmd,rnum)
    if self.requestArr[1]~=nil then
         if self.requestArr[1][3]==cmd and  (cmd=="user.login" or self.requestArr[1][5]==rnum) then
              self.requestArr[1]=nil
              local waitRequest={}
              for k,v in pairs(self.requestArr) do
                    if v~=nil then
                        table.insert(waitRequest,v)
                    end
              end
              self.requestArr=nil
              self.requestArr=waitRequest
              self.isSending=false
              self:realSendRequest()
         end
    end
end

--连接服务器
function socketHelper:socketConnect(host,port,connectHandler)
    local function netHandler(...)
         base:netHandler(...)
    end
    base:setWait()
    SocketHandler:shared():registerCheckNetHandler(netHandler)
    SocketHandler:shared():connectServer(host,port,connectHandler) --连接服务器
end

--连接聊天服务器
function socketHelper:chatSocketConnect(host,port)
    SocketHandler:shared():connectChatServer(host,port) --连接服务器
end
--登出聊天服务器
function socketHelper:chatServerLogout(uid,token,ts)
    local tb={}
    tb["type"]="quit"
    tb["uid"]=base.curUid
    tb["nickname"]=playerVoApi:getPlayerName()
    tb["access_token"]=base.access_token
    tb["ts"]=base.logints
    local aid=playerVoApi:getPlayerAid()
    if aid and tonumber(aid) then
        tb["channel"]=tonumber(aid)+1
    end
    local requestStr=G_Json.encode(tb)
    print("登出聊天服务器",requestStr)
    --G_Json.encode(tb)
    SocketHandler:shared():sendChatRequest(requestStr)
end
--登录聊天服务器
function socketHelper:chatServerLogin(uid,token,ts,isBattle)
    local tb={}
    tb["type"]="login"
    if isBattle==true then
        tb["type"]="battle"
        tb["battle"]=10000
    end
    tb["uid"]=uid
    tb["nickname"]=playerVoApi:getPlayerName()
    tb["access_token"]=token
    tb["ts"]=ts
    --local alliance=allianceVoApi:getSelfAlliance()
    local aid=playerVoApi:getPlayerAid()
    --if alliance and alliance.aid and tonumber(alliance.aid) then
    if aid and tonumber(aid) then
        tb["channel"]=tonumber(aid)+1
    end
    if base.platformUserId~=nil then
        local pid=base.platformUserId
        if tonumber(base.platformUserId) == nil then
            pid = Split(base.platformUserId,"_")[2]
        end

        if G_curPlatName() =="9001001" or G_curPlatName() =="9003001" or G_curPlatName() =="9001007" then
            local thetmpTb={}
            thetmpTb["action"]="getChannel"
            local thecjson=G_Json.encode(thetmpTb)
            local thechannelid = G_accessCPlusFunction(thecjson)
            if thechannelid and thechannelid~="" then
                local mainChannelID=Split(thechannelid,"_")[1]
                if mainChannelID then
                    local len=string.len(pid)-string.len(mainChannelID)
                    if string.len(pid)>len then
                        local temStr=string.sub(pid, len+1, -1)
                        if temStr and temStr==mainChannelID then
                            pid=string.sub(pid, 1, len)
                        end
                    end
                end
            end
        end
        tb["platId"]=pid
    else
        tb["platId"]="p"..uid
    end

    local timeStr=deviceHelper:base64Encode(tostring(math.random(10,99)..tostring(ts)))
        
    local qStr=string.sub(timeStr,1,2)
        
    local hStr=string.sub(timeStr,3)

    local keystrs=deviceHelper:base64Encode(tostring(math.random(5,1000000)*2.3))

        
    local urlParm=qStr..string.sub(keystrs,1,5)..hStr
    
    tb["pstr"]=urlParm


    local requestStr=G_Json.encode(tb)
    print("登录聊天服务器",requestStr)
    --G_Json.encode(tb)
    SocketHandler:shared():sendChatRequest(requestStr)
end
--发送聊天信息
function socketHelper:sendChatMsg(channel,sender,sendername,reciver,recivername,content,isCheckExist,isHttpEncrypt)
    local ptb=content or {}
    local isPublic=ptb.isPublic or false
    local callFun=ptb.callFun or nil
    ptb.callFun=nil
    if content then
        content.aName=playerVoApi:getPlayerAname()
        -- 名片
        local usingCard,cardCd = playerVoApi:getUsingCard()
        if usingCard then
            content.usingCard = usingCard
            content.cardCd = cardCd
        end
    end
    local sendTime=base.serverTime
    local tb={}
    local chatType="chat"
    if content and content.moreType=="list" then
        chatType="list"
    end
    tb["type"]=chatType
    tb["channel"]=channel
    tb["sender"]=base.curUid
    tb["sendername"]=sendername
    tb["reciver"]=reciver
    tb["recivername"]=recivername
    tb["content"]=content
    tb["ts"]=base.serverTime
    tb["zoneid"]=base.curZoneID
    if G_is3KwanPlat() then
        if G_curPlatName() =="9001001" or G_curPlatName() =="9003001" or G_curPlatName() =="9001007" then
            local thetmpTb={}
            thetmpTb["action"]="getChannel"
            local thecjson=G_Json.encode(thetmpTb)
            local thechannelid = G_accessCPlusFunction(thecjson)
            if thechannelid and thechannelid~="" then
                local mainChannelID=Split(thechannelid,"_")[1]
                if mainChannelID then
                    tb["channelid"]=mainChannelID
                end
            end
        elseif G_curPlatName() =="9002002" then
             tb["channelid"]="74"
        else
             tb["channelid"]="0"
        end
        tb["zonename"]=GetServerNameByID(base.curZoneID)

        tb["kkkPlatName"]= G_get3KwanPlatName()
        tb["userip"]     = tostring(base.client_ip)

        if base.platformUserId~=nil then
            local pid=base.platformUserId
            if tonumber(base.platformUserId) == nil then
                pid = Split(base.platformUserId,"_")[2]
            end

            if G_curPlatName() =="9001001" or G_curPlatName() =="9003001" or G_curPlatName() =="9001007" then
                local thetmpTb={}
                thetmpTb["action"]="getChannel"
                local thecjson=G_Json.encode(thetmpTb)
                local thechannelid = G_accessCPlusFunction(thecjson)
                if thechannelid and thechannelid~="" then
                    local mainChannelID=Split(thechannelid,"_")[1]
                    if mainChannelID then
                        local len=string.len(pid)-string.len(mainChannelID)
                        if string.len(pid)>len then
                            local temStr=string.sub(pid, len+1, -1)
                            if temStr and temStr==mainChannelID then
                                pid=string.sub(pid, 1, len)
                            end
                        end
                    end
                end
            end
            tb["platId"]=pid
        else
            tb["platId"]="p"..base.curUid
        end

        -- 3k渠道聊天参数增加累计充值金额
        tb["content"].roleCh = playerVo:getCost()
    end
    

    if isPublic==true then
        local function callbk(fn,data)
            local sData=G_Json.decode(data)
            socketHelper:receivedResponse(sData.cmd,sData.rnum)
            tb["mkey"]=sData.chatStr
            tb["ts"]=sendTime
            if G_Json.encode(tb)==nil or G_Json.encode(tb)==false then
                do return end
            end
            local  requestStr= G_Json.encode(tb)
            print("发送喇叭信息",requestStr)

            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if callFun then
                        callFun()
                    end
                end
            end
            socketHelper:chat_public_msg({msg=tb}, realSwitchSubTab)
        end

        socketHelper:ChatEncrypt(callbk,isCheckExist)
    elseif base.chatHttpEncrypt and base.chatHttpEncrypt==1 and isHttpEncrypt and isHttpEncrypt==true then
        local function sendReport(retStr)
            if retStr and retStr~="" then
                local retData=G_Json.decode(retStr)
                if(retData["ret"]==0 or retData["ret"]=="0")then
                    socketHelper:receivedResponse(retData.cmd,retData.rnum)
                    tb["mkey"]=retData.chatStr
                    tb["ts"]=sendTime
                    if G_Json.encode(tb)==nil or G_Json.encode(tb)==false then
                        do return end
                    end
                    local  requestStr=  G_Json.encode(tb)
                    print("发送聊天信息",requestStr)
                    SocketHandler:shared():sendChatRequest(requestStr)
                end
            end
        end
        local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/chatrecord/encrypt?"
        local reqTb = {ts=sendTime,uid=base.curUid,zoneid=base.curZoneID,cmd="chat.encrypt",rnum=self.requestID}
        local retStr=G_sendHttpRequest(httpUrl,"",reqTb)
        sendReport(retStr)
    else
       local function callbk(fn,data)
            local sData=G_Json.decode(data)
            socketHelper:receivedResponse(sData.cmd,sData.rnum)
            tb["mkey"]=sData.chatStr
            tb["ts"]=sendTime
            if G_Json.encode(tb)==nil or G_Json.encode(tb)==false then
                do return end
            end
            local  requestStr= G_Json.encode(tb)
            print("发送聊天信息",requestStr)
            SocketHandler:shared():sendChatRequest(requestStr)
        end

        socketHelper:ChatEncrypt(callbk,isCheckExist)
    end

end


--聊天加密
function socketHelper:ChatEncrypt(callback,isCheckExist)
    local tb = {}
    tb["cmd"]="chat.encrypt"
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"],false,isCheckExist)

end


--添加数据请求队列
--isCheckExist 是否检测已经存在，目前只有聊天改变数据和系统公告不检测
function socketHelper:sendRequest(str,callback,cmd,isShowLoadingWhenNetErr,isCheckExist)
    if isCheckExist==nil then
        isCheckExist=true
    end
    if isShowLoadingWhenNetErr==nil then
        isShowLoadingWhenNetErr=true
    end
    if isShowLoadingWhenNetErr==true then
        base:setWait()
    end
    local has=false
    for k,v in pairs(self.requestArr) do
        print("已经存在了吗？",cmd,v[3])
        if v~=nil and v[3]==cmd and isCheckExist==true then
            has=true
        end
    end
    if has==false then
        table.insert(self.requestArr,{str,callback,cmd,isShowLoadingWhenNetErr,self.requestID})
    else
        do
            return
        end
    end
    if self.isSending==false and  #self.requestArr==1 then
        -- if debug and debug.traceback then
        --     local str="socket send".."\n\n\n<<<<<<"..G_getAllOpenDialogName().."\n\n\n>>>>>>"..debug.traceback()
        --     G_BuglyLog(str)
        -- end

        self.isSending=true
        self:realSendRequest()
    end
end
--真正发送请求
function socketHelper:realSendRequest()
    if self.requestArr[1]~=nil then
        
        self.requestArr[1]["sendTime"]=G_getCurDeviceMillTime()
        local requestTb=G_Json.decode(tostring(self.requestArr[1][1]))
        requestTb["logints"]=base.logints
        requestTb["access_token"]=base.access_token
        local newStr=G_Json.encode(requestTb)
        SocketHandler:shared():sendRequest(newStr,self.requestArr[1][2],self.requestArr[1][3],self.requestArr[1][4])
    end
end

function  socketHelper:tick()
    SocketHandler:shared():getData()
    
end

function socketHelper:slowTick()
    if self.requestArr~=nil and self.requestArr[1]~=nil then
         if tonumber(self.requestArr[1]["sendTime"])~=nil then 
                if  (G_getCurDeviceMillTime()-tonumber(self.requestArr[1]["sendTime"]))>=12000 then
                     self:cancleAllWaitQueue()
                end
         end
    end
end


--添加公共参数
function socketHelper:addBaseInfo(tb,tag)
    self.requestID=self.requestID+1
    print("用户ID:==",playerVoApi:getUid())
    tb["uid"]=(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid())
    tb["ts"]=base.serverTime
    tb["rnum"]=self.requestID
    tb["zoneid"]=base.curZoneID
    if newGuidMgr and newGuidMgr:isNewGuiding()==true and tb["cmd"]~="user.sync" then
        tb["tutorial"]=newGuidMgr:getTaskID(tb["cmd"])
    elseif newGuidMgr and playerVoApi:getTutorial()==9 and newGuidMgr:isNewGuiding()==false and tb["cmd"]=="user.sync" then
        tb["tutorial"]=10
    end
    tb["access_token"]=base.access_token
    tb["logints"]=base.logints
    tb["version"]=G_Version
    tb["client_ip"]=base.client_ip
    tb["pname"]=base.platusername
    tb["platid"]=(base.platformUserId==nil and G_getTankUserName() or tostring(base.platformUserId))
    if string.find(tb["platid"],"_")~=nil then
        tb["rplatid"]=Split(tb["platid"],"_")[2]
    end

    if platCfg.platFormNameFromClient~=nil then
        tb["bplat"]=platCfg.platFormNameFromClient[G_curPlatName()]
        if tb["bplat"]==nil then
            tb["bplat"]=G_curPlatName()
        end
    else
        tb["bplat"]=G_curPlatName()
    end
    if G_curPlatName() =="9003001" then
        local thetmpTb={}
        thetmpTb["action"]="getChannel"
        local thecjson=G_Json.encode(thetmpTb)
        local thechannelid = G_accessCPlusFunction(thecjson)
        local mainChannelID=Split(thechannelid,"_")[1]

        if platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]~=nil then
            tb["appid"]=platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]
        end
    else
        if platCfg.platCfgAppid[G_curPlatName()]~=nil then
            tb["appid"]=platCfg.platCfgAppid[G_curPlatName()]
        end
    end
    require "luascript/script/game/gamemodel/push/pushController"
    if(pushController:checkPushServiceVersion()==2)then
        tb["push"]={}
        tb["push"]["binid"]=pushController:getUserID()
        tb["push"]["tb"]=pushController:getModuleTb()
    end
    if(G_isIOS())then
        tb["system"]="ios"
    else
        tb["system"]="android"
    end
    if  G_isKakao() == true  and tb["cmd"] == "user.dailylottery" then
        tb["bh"]=3 --保留版号版本的稀土资源获得，但是没有兑换次数的限制
    else
        tb["bh"]=G_getBHVersion()
    end
    tb["lang"]=G_CurLanguageName

    local tmpTbGetChannel={}
    tmpTbGetChannel["action"]="getChannel"
    local cjsonGetChannel=G_Json.encode(tmpTbGetChannel)
    local thechannelid = G_accessCPlusFunction(cjsonGetChannel)

    tb["channelid"]=thechannelid
    if tag~=1 and (tb["cmd"]=="map.get" or tb["cmd"]=="map.scout") then
        tb["kuangchan"]=G_getChatEncrypt(base.serverTime,tb["uid"],base.curZoneID)
    end

end

--升级建筑请求接口
function socketHelper:upgradeBuild(bid,btype,callback)
    local tb={}
    tb["cmd"]="building.upgrade"
    tb["params"]={bid=bid,buildType=btype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("请求",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

    if bid==1 or bid=="1" then
        G_buildLv()
    end


    if bid==1 or bid=="1" then
        G_sendGerEvent("e1005")
    elseif bid==3 or bid=="3" then
        G_sendGerEvent("e1002")
    elseif btype==1 or btype=="1" then
        G_sendGerEvent("e1009")
    elseif btype==4 or btype=="4" then
        G_sendGerEvent("e1008")
    end
end


--拆除建筑
function socketHelper:removeBuild(bid,btype,callback)
    local tb={}
    tb["cmd"]="building.remove"
    tb["params"]={bid=bid,buildType=btype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("拆除",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--取消建筑升级
function socketHelper:cancleUpgradeBuild(bid,btype,callback)
    local tb={}
    tb["cmd"]="building.cancel"
    tb["params"]={bid=bid,buildType=btype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("取消建筑升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--加速升级建筑
function socketHelper:superUpgradeBuild(bid,btype,callback)
    local leftTime=buildingVoApi:getUpgradeLeftTime(bid)
    local needGemsNum=math.max(0, TimeToGems(leftTime-playerVoApi:getFreeTime()))

    local tb={}
    tb["cmd"]="building.speedup"
    tb["params"]={bid=bid,buildType=btype,cost=needGemsNum}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("加速建筑升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--生产道具接口
function socketHelper:produceProps(pid,nums,callback)
    local tb={}
    --tb["cmd"]="proc.upgrade"
	tb["cmd"]="prop.upgrade"
    tb["params"]={pid=pid,nums=nums}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("生产道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--加速生产道具接口
function socketHelper:speedUpProps(slotid,pid,nums,callback)
    local tb={}
    --tb["cmd"]="proc.speedup"
	tb["cmd"]="prop.speedup"
    tb["params"]={pid=pid,nums=nums,slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("加速生产道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--取消生产道具接口
function socketHelper:cancelProps(slotid,pid,nums,callback)
    local tb={}
    --tb["cmd"]="proc.cancel"
	tb["cmd"]="prop.cancel"
    tb["params"]={pid=pid,nums=nums,slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("删除生产道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--科技研究
function socketHelper:upgradeTech(tid,callback)
    local tb={}
    tb["cmd"]="tech.upgrade"
    tb["params"]={tid=tid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("科技研究",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--取消科技研究
function socketHelper:cancleUpgradeTech(tid,callback)
    local tb={}
    tb["cmd"]="tech.cancel"
    tb["params"]={tid=tid,slotid=technologySlotVoApi:getSlotByTid(tid).slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("取消科技研究",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--加速科技研究
function socketHelper:superUpgradeTech(tid,callback)
    local leftTime=technologyVoApi:leftTime(tid) or 0
    if leftTime==0 and totalTime==0 then
        local slotVo=technologySlotVoApi:getSlotByTid(tid)
       if slotVo and slotVo.timeConsume then
            leftTime=slotVo.timeConsume
        end
    end
    local needGemsNum=math.max(0, TimeToGems(leftTime-playerVoApi:getFreeTime()))

    local tb={}
    tb["cmd"]="tech.speedup"
    tb["params"]={tid=tid,slotid=technologySlotVoApi:getSlotByTid(tid).slotid, cost=needGemsNum}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("加速科技研究",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end

--生产坦克接口
function socketHelper:addTanks(bid,aid,nums,callback)
    local tb={}
    tb["cmd"]="troop.add"
    tb["params"]={bid=bid,aid=aid,nums=nums}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("生产坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--加速坦克接口
function socketHelper:speedupTanks(bid,slotid,aid,nums,callback)
    local tb={}
    tb["cmd"]="troop.speedup"
    tb["params"]={bid=bid,aid=aid,nums=nums,slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("加速生产坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--取消坦克接口
function socketHelper:cancleTanks(bid,slotid,aid,nums,callback)
    local tb={}
    tb["cmd"]="troop.cancel"
    tb["params"]={bid=bid,aid=aid,nums=nums,slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("取消生产坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--改装坦克接口
function socketHelper:upgradeTanks(bid,aid,nums,callback)
    local tb={}
    tb["cmd"]="troop.upgrade"
    tb["params"]={bid=bid,aid=aid,nums=nums}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改装坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--加速改装坦克接口
function socketHelper:speedupUpgradeTanks(bid,slotid,aid,nums,callback)
    local tb={}
    tb["cmd"]="troop.upgradespeedup"
    tb["params"]={bid=bid,aid=aid,nums=nums,slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("加速改装坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--取消改装坦克接口
function socketHelper:cancelUpgradeTanks(bid,slotid,aid,nums,callback)
    local tb={}
    tb["cmd"]="troop.upgradecancel"
    tb["params"]={bid=bid,aid=aid,nums=nums,slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("取消改装坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--升级技能接口
function socketHelper:upgradeSkill(sid,lv,callback)
    local tb={}
    tb["cmd"]="skill.upgrade"
    tb["params"]={sid=sid,lv=lv}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("升级技能",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--重置技能接口
function socketHelper:resetSkill(callback)
    local tb={}
    tb["cmd"]="skill.reset"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("重置技能",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--购买道具
function socketHelper:buyProc(pid,callback,num, activeName)
    self:sendReq("prop.buy", {pid=pid,num=num,activeName = activeName}, callback)
end

--使用道具
--usegem 是否花费金币
--ug 使用需要消耗其他道具时：1.道具不足时会消耗金币
--nickname 使用雷达的时候传的nickname
function socketHelper:useProc(pid,useGem,callback,ug,nickname,count)
    local tb={}
    --tb["cmd"]="proc.use"
	tb["cmd"]="prop.use"
    tb["params"]={pid=pid,useGem=useGem,ug=ug,nickname=nickname,count=count}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("使用道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--关卡战斗
function socketHelper:startBattleForNPC(data,callback)
    local tb={}
    tb["cmd"]="challenge.battle"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("进攻关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:userLogin(callback,uid,name,pwd,ifShowLoading)
    local tb={}
    tb["cmd"]="user.login"
    self:addBaseInfo(tb,1)
    if uid~=0 then
        tb["uid"]=uid
    end
    local uname,upwd
    if name~=nil and name~="" then
         uname=name
    else
         uname=G_getTankUserName()
    end
    
    if pwd~=nil and pwd~="" then
        upwd=pwd
    else
        upwd=G_getTankUserPassWord()
    end
    tb["isbind"]=G_getIsBind(uname)
    tb["params"]={username=uname,password=upwd}
    tb["luaV"]=G_luaVersion()
    tb["platName"]=G_curPlatName()
    tb["deviceid"]=G_getDeviceid()
    tb["LStatus"]=G_getStartStatus()
    local requestStr=G_Json.encode(tb)
    print("用户登陆",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],ifShowLoading)
end

--购买建筑队列
function socketHelper:buyBuildingSlot(callback)
    local tb={}
    tb["cmd"]="user.buyslot"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买建筑队列",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end


--请求获取世界地图数据
function socketHelper:getWorldMap(x1,y1,x2,y2,goldmine,callback,invaderFlag)
    local tb={}
    tb["cmd"]="map.get"
    tb["deviceid"]=G_getDeviceid()
    tb["params"]={x1=x1,y1=y1,x2=x2,y2=y2,goldMine=goldmine}
    if invaderFlag then
        tb["params"].invader = invaderFlag
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("请求世界地图",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end

--资源同步
function socketHelper:userSync(callback,isDomainWar)
    local tb={}
    tb["cmd"]="user.sync"
    tb["params"]={}
    if isDomainWar then -- 海域战争战斗期，需要同步数据
        tb["params"].adwFlag = isDomainWar
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("资源同步",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end

--修理坦克
function socketHelper:repairTanks(costtype,params,callback)
    local tb={}
    tb["cmd"]="troop.repair"
    tb["params"]={costtype=costtype,aidNum=params}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("修理坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--打开邮件列表
function socketHelper:emailList(type,mineid,maxeid,callback,isPage,ifShowLoading)
    local tb={}
    tb["cmd"]="mail.list"
	tb["params"]={type=type,mineid=mineid,maxeid=maxeid}
	if isPage~=nil then
		tb["params"].isPage=isPage
	end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("打开邮件列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],ifShowLoading)
end

--发送邮件
function socketHelper:sendEmail(data,callback)
    local tb={}
    tb["cmd"]="mail.send"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("发送邮件",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--邮件设置已读  战报返回战报数据
function socketHelper:readEmail(type,eid,callback)
    local tb={}
    tb["cmd"]="mail.read"
    tb["params"]={type=type,eid=eid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("邮件设置已读",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--type的邮件全部设置已读  
function socketHelper:readEmailAll(type,callback)
    local tb={}
    tb["cmd"]="mail.readAll"
    tb["params"]={type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("全部邮件设置已读",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--删除邮件 无eid则按类型删除
function socketHelper:deleteEmail(type,eid,callback)
    local tb={}
    tb["cmd"]="mail.delete"
	tb["params"]={type=type}
	if eid then
		tb["params"]={type=type,eid=eid}
	end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("删除邮件",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--收藏坐标
function socketHelper:markBookmark(type,name,mapx,mapy,callback)
    local tb={}
    tb["cmd"]="bookmark.mark"
    tb["params"]={type=type,name=name,mapx=mapx,mapy=mapy}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("收藏坐标",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--收藏坐标
function socketHelper:updateBookmark(mark,callback)
    local tb={}
    tb["cmd"]="bookmark.update"
    tb["params"]={mark=mark}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("更新收藏坐标",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--删除坐标
function socketHelper:removeBookmark(mid,callback)
    local tb={}
    tb["cmd"]="bookmark.delete"
    tb["params"]={mid=mid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("删除坐标",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--设置防守坦克
function socketHelper:setdefenseTroop(troopsTb,callback)
    local tb={}
    tb["cmd"]="troop.setdefense"
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("设置防守坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--打开关卡面板
function socketHelper:challengelist(minsid,maxsid,callback)
    local tb={}
    tb["cmd"]="challenge.list"
    tb["params"]={minsid=minsid,maxsid=maxsid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("打开关卡面板",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--进攻地图
--param targetid: 进攻的坐标
--param fleetinfo: 出战的部队
--param isGather: 是否驻守采集
--param isHelp: 是否驻防
--param callback: 回调
--param hero: 出战将领
--param rebelType: 攻击叛军的时候使用，是否是高级攻击
--param anneal:是否是攻打名将试炼目标点（不是的话就不传了）
--param territoryFlag:1=军团领地采集
function socketHelper:attackTroop(targetid,fleetinfo,isGather,isHelp,callback,hero,apc,equip,rebelType,isLandType,territoryFlag,seaWarFlag,planePos,sequipSkill, at,paramTb)
    local tb={}
    tb["cmd"]="troop.attack"
    local troopsTb={targetid=targetid,fleetinfo=fleetinfo,isGather=isGather,isHelp=isHelp,hero=hero,apc=apc,equip=equip,sequipSkill=sequipSkill, at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_KD)
    tb["params"]=troopsTb
    if(rebelType)then
        tb["params"].rebel=rebelType
    end
    if(isLandType==8)then
        tb["params"].anneal=1
    end
    if territoryFlag then
        tb["params"].territoryFlag=1
    end
    if seaWarFlag then
        tb["params"].seaWarFlag=seaWarFlag
    end
    if(planePos)then
        tb["params"].plane=planePos
    end

    -- 欧米伽小队 ship代表进攻次数
    if isLandType == G_landType_omegaTeam and paramTb and paramTb.omgAttackNum then
        tb["params"].ship=paramTb.omgAttackNum
    end

    -- 战机革新死都技能使用
    if paramTb and paramTb.isdeadfight then
        tb["params"].isdeadfight=paramTb.isdeadfight
    end

    -- 集结 队员前往队长基地标识，用于计算行军速度加成
    if paramTb and paramTb.mass then
        tb["params"].mass=paramTb.mass
    end

    -- 银龙部队进攻
    if isLandType == G_landType_acYlbd then
        tb["params"].ylbd=1
    end

    -- 元宵城堡帮助建造
    if isLandType == G_landType_acYxcb then
        tb["params"].yxcb=1
    end

    -- 佣兵挑战进攻小怪 help = 0 自己的    1 别人的
    if isLandType == G_landType_YbtzMonster or isLandType == G_landType_YbtzBoss then
        if paramTb.help and isLandType == G_landType_YbtzMonster then
            tb["params"].help=paramTb.help
        end
        if paramTb.reqCmd then
            tb["cmd"]=paramTb.reqCmd
        end
        if paramTb.massuid then
            tb["params"].massuid=paramTb.massuid
        end
    end
    
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("进攻地图",requestStr)

    -- 1-5:5种资源  6:玩家 
    if isLandType<6 then
        G_sendGerEvent("e1006")
    elseif isLandType==6 then
        G_sendGerEvent("e1007")
    end

    self:sendRequest(requestStr,callback,tb["cmd"])
end

--地图侦查
function socketHelper:mapScout(target,callback,captchaIndex)
    local tb={}
    tb["cmd"]="map.scout"
    tb["params"]={target=target,captcha=captchaIndex}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("地图侦查",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--舰队返回
function socketHelper:troopBack(cid,callback)
    local tb={}
    tb["cmd"]="troop.back"
    tb["params"]={cid=cid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("舰队返回",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--协防舰队返回
function socketHelper:helpTroopBack(cid,huid,callback)
    local tb={}
    tb["cmd"]="troop.back"
    tb["params"]={cid=cid,huid=huid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("协防舰队返回",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--舰队进攻加速
function socketHelper:cronAttack(cronid,target,attacker,usegem,callback)
    local tb={}
    tb["cmd"]="cron.attack"
    tb["params"]={cronid=cronid,target=target,attacker=attacker,usegem=usegem}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("舰队进攻加速",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--舰队返回加速
function socketHelper:troopBackSpeedup(cid,callback)
    local tb={}
    tb["cmd"]="troop.backspeedup"
    tb["params"]={cid=cid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("舰队返回加速",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--岛屿搬迁
function socketHelper:baseChange(callback,x,y)
    local tb={}
    tb["cmd"]="user.basemove"
    if x==nil then
        tb["params"]={}
    else
        tb["params"]={target={x,y}}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("岛屿搬迁",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end

--统御升级 说明:有书则先用书，无书会自动使用宝石
function socketHelper:troopsUp(callback)
    local tb={}
    tb["cmd"]="user.troopsup"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("统御升级",requestStr)

    self:sendRequest(requestStr,callback,tb["cmd"])
end


--授勋
function socketHelper:dailyHonors(type,callback)
    local tb={}
    --tb["cmd"]="userinfo_ext.dailyhonors"
	tb["cmd"]="user.dailyhonors"
    tb["params"]={type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("授勋",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--升级军衔
function socketHelper:rankUp(callback)
    local tb={}
    tb["cmd"]="user.rankup"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("升级军衔",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日军响
function socketHelper:gratisgoods(callback)
    local tb={}
    --tb["cmd"]="userinfo_ext.gratisgoods"
	tb["cmd"]="user.dailyaward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日军响",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日乐透
function socketHelper:luckygoods(type,callback)
    local tb={}
    --tb["cmd"]="userinfo_ext.luckygoods"
	tb["cmd"]="user.dailylottery"
    tb["params"]={type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日乐透",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--购买能量
function socketHelper:buyEnergy(callback)
    local tb={}
    --tb["cmd"]="userinfo_ext.buyenergy"
	tb["cmd"]="user.buyenergy"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买能量",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--完成任务
function socketHelper:taskFinish(taskid,callback)
    local tb={}
    tb["cmd"]="task.finish"
    tb["params"]={taskid=taskid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("完成任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--选择日常任务
function socketHelper:dailytaskSelect(taskid,callback)
    local tb={}
    tb["cmd"]="dailytask.select"
    tb["params"]={taskid=taskid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("选择日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--放弃日常任务
function socketHelper:dailytaskCancel(taskid,callback)
    local tb={}
    tb["cmd"]="dailytask.cancel"
    tb["params"]={taskid=taskid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("放弃日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--重置日常任务
function socketHelper:dailytaskReset(callback)
    local tb={}
    tb["cmd"]="dailytask.reset"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("重置日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--完成日常任务
function socketHelper:dailytaskFinish(taskid,useGem,callback)
    local tb={}
    tb["cmd"]="dailytask.finish"
    tb["params"]={taskid=taskid}
	if useGem then
		tb["params"]["useGem"]=1
	end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("完成日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--刷新日常任务
function socketHelper:dailytaskRefresh(callback)
    local tb={}
    tb["cmd"]="dailytask.refresh"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("完成日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--完成新的日常任务
function socketHelper:dailytaskFinishNew(taskid,callback)
    local tb={}
    tb["cmd"]="dailytask.finishnew"
    tb["params"]={taskid=taskid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("完成新的日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--获取新的日常任务
function socketHelper:dailytaskGet(callback)
    local tb={}
    tb["cmd"]="dailytask.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取新的日常任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--跳过新手引导
function socketHelper:skipNewGuid(callback)
    local tb={}
    tb["cmd"]="user.sync"
    tb["params"]={}
    self:addBaseInfo(tb)
    tb["tutorial"]=9
    local requestStr=G_Json.encode(tb)
    print("跳过新手",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end

--排行榜 type类型 1为战斗力 2为关卡 3为荣誉
function socketHelper:ranking(type,page,callback)
    local tb={}
	if type==nil or type==1 then
		tb["cmd"]="ranking.fc"
	elseif type==2 then
		tb["cmd"]="ranking.challenge"
	elseif type==3 then
		-- tb["cmd"]="ranking.honors"
        tb["cmd"] = "user.getnewranklist"
	end
    tb["params"]={}
	if page~=nil and type ~= 3 then
    -- if page~=nil then
		tb["params"].page=page
	end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--同步 请求是否有新事件
function socketHelper:userEvent(callback)
    local tb={}
	tb["cmd"]="user.event"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新事件",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end

--游戏设置开关 sid:s1"建造,生产完成",s2"能量恢复满",s3"自动补充防御舰队",s4"攻打野地默认驻守",s5"音乐设置",s6"音效设置",switch:1开,0关
function socketHelper:gameSettings(sid,switch,callback)
    local tb={}
	tb["cmd"]="user.gamesetting"
    tb["params"]={sid=sid,switch=switch}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("自动补充防御舰队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--检测此玩家是否创建过账号
function socketHelper:userCheck(uid,username,callback)
    local tb={}
	tb["cmd"]="user.check"
    tb["params"]={username=username}
    self:addBaseInfo(tb,1)
    tb["uid"]=uid
    local requestStr=G_Json.encode(tb)
    print("检测用户账号",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end

function socketHelper:userSigup(uid,username,password,nickname,pic,callback)
    local tb={}
	tb["cmd"]="user.sigup"
    tb["params"]={username=username,password=password,nickname=nickname,pic=pic}
    self:addBaseInfo(tb)
    tb["uid"]=uid
    local requestStr=G_Json.encode(tb)
    --print("user.sigup",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end
--绑定账号
function socketHelper:bindingAccount(callback)
    local tb={}
	tb["cmd"]="user.bind"
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("绑定账号领取金币",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--修改密码
function socketHelper:changePassword(oldpassword,newpassword,callback)
    local tb={}
	tb["cmd"]="user.pwdupdate"
    tb["params"]={oldpassword=oldpassword,newpassword=newpassword}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("修改密码",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--支付请求
function socketHelper:userPayment(iapOrder,sandbox,callback,key)
    sandbox=nil
    local tb={}
	tb["cmd"]="user.payment"
        local thepid = tostring((base.platformUserId==nil and G_getTankUserName() or base.platformUserId))
    tb["params"]={iapOrder=iapOrder,sandbox=sandbox,pid=thepid,ulvl=playerVoApi:getPlayerLevel(),viplvl=playerVoApi:getVipLevel(),curType=GetMoneyName()}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    if G_curPlatName()=="0" then --坦克台湾版目前还是socket的形式
        print("支付请求socket形式",requestStr)
        self:sendRequest(requestStr,callback,tb["cmd"],false)
    end
    self:receivedResponse(tb["cmd"],tb["rnum"])
end


--安卓支付请求
function socketHelper:userPaymentForAndroid(parmTb,platform,callback)
    self:addBaseInfo(parmTb)
    
    parmTb["rulv"]=tostring(playerVoApi:getPlayerLevel())
    parmTb["rvlv"]=tostring(playerVoApi:getVipLevel())
   -- parmTb["rpid"] = tostring((base.platformUserId==nil and G_getTankUserName() or base.platformUserId))

    

    requestStr=G_Json.encode(parmTb)
    deviceHelper:luaPrint(requestStr)
    requestStr = deviceHelper:base64Encode(requestStr)
    deviceHelper:luaPrint(requestStr)  
    local httpUrl= G_getPlatFormPayUrl()    -- "http://test.raysns.com:8082/googleplay/payment.php" --  serverCfg.payUrl 
   deviceHelper:luaPrint("pay success")
   deviceHelper:luaPrint(httpUrl)  
    local retstr=HttpRequestHelper:sendHttpRequestPost(httpUrl,"pm="..requestStr)
    callback("",retstr)
end



--新手7日礼包
function socketHelper:newuseraward(day,callback)
    local tb={}
	tb["cmd"]="user.newuseraward"
    tb["params"]={day=day}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新手7日礼包",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"])
end

--发送feed奖励,每日前3次奖励
function socketHelper:feedsaward(paramType,callback,activeName)
    local tb={}
	tb["cmd"]="user.feedsaward"
    tb["params"]={type=paramType,activeName=activeName}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("发送feed奖励",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团列表
function socketHelper:allianceList(callback,rc)
    local tb={}
    tb["cmd"]="alliance.list"
    tb["params"]={rc=rc}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--活动奖励
function socketHelper:activeReward(type,callback)
    local tb={}
	tb["cmd"]="active."..type
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("活动奖励",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"])
end

--创建军团
function socketHelper:allianceCreate(consumeType,foreignNotice,name,joinType,flagType,callback)
    local tb={}
    tb["cmd"]="alliance.create"
    if(flagType~=nil)then
        tb["params"]={consumeType=consumeType,foreignNotice=foreignNotice,name=name,joinType=joinType,logo=flagType}
    else
        tb["params"]={consumeType=consumeType,foreignNotice=foreignNotice,name=name,joinType=joinType}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("创建军团",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--申请加入军团
function socketHelper:allianceJoin(aid, isAuto, callback)
    local tb={}
    tb["cmd"]="alliance.join"
    if isAuto == 0 then 
        tb["params"]={aid=aid}
    else
        if aid == 0 then 
            tb["params"]={isAuto=isAuto}
        else
            tb["params"]={aid=aid, isAuto=isAuto}
        end
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("申请加入军团",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--检索军团 返回data.alliance.findlist
function socketHelper:allianceFind(name,callback)
    local tb={}
    tb["cmd"]="alliance.find"
    tb["params"]={name=name}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("检索军团",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 修改成员信息(职位和签名) 返回data.alliance
-- 参数：
-- int aid 军团id
-- 修改签名：string signature 成员签名    修改签名
-- 修改职位：int memuid=1000333 成员id，int role=1 权限标识
function socketHelper:allianceEditmember(aid,signature,memuid,role,callback)
    local tb={}
    tb["cmd"]="alliance.editmember"
    tb["params"]={aid=aid,signature=signature,memuid=memuid,role=role}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("修改成员信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:allianceSetrole(aid,role,memuid,callback)
    local tb={}
    tb["cmd"]="alliance.setrole"
    tb["params"]={aid=aid,role=role,memuid=memuid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("修改成员职位",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 离开或踢出军团 返回data.alliance
-- 参数：
-- int aid 申请的军团id 
-- int memuid 成员uid  如果有此参数，则踢除此用户（权限检测），否则是离开
function socketHelper:allianceQuit(aid,memuid,callback)
    local tb={}
    tb["cmd"]="alliance.quit"
    tb["params"]={aid=aid,memuid=memuid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("离开或踢出军团",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 拒绝成员的申请 返回data.alliance
-- 参数：
-- int aid 申请的军团id 
-- int memuid 申请人的uid，如果无，则是全部拒绝
function socketHelper:allianceDeny(aid,memuid,callback)
    local tb={}
    tb["cmd"]="alliance.deny"
    tb["params"]={aid=aid,memuid=memuid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("拒绝成员的申请",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 取消申请
-- 参数：
-- int aid 申请的军团id 
-- int joinuid 申请人的uid，如果无，则是全部拒绝
function socketHelper:allianceCanceljoin(aid,joinuid,callback)
    local tb={}
    tb["cmd"]="alliance.canceljoin"
    tb["params"]={aid=aid,joinuid=joinuid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("取消申请",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 修改工会信息   返回更新后的军团信息
-- 参数：
-- int aid 军团id 
-- string internalNotice 内部公告
-- string foreignNotice 外部公告
-- int joinNeedLv 加入需要的等级
-- int joinNeedFc 加入需要的战斗力
-- int joinType 0是自由加入，1是需要审批
function socketHelper:allianceEdit(aid,internalNotice,foreignNotice,joinNeedLv,joinNeedFc,joinType,flagType,callback)
    local tb={}
    tb["cmd"]="alliance.edit"
    if(flagType~=nil)then
        tb["params"]={aid=aid,internalNotice=internalNotice,foreignNotice=foreignNotice,joinNeedLv=joinNeedLv,joinNeedFc=joinNeedFc,joinType=joinType,logo=flagType}
    else
        tb["params"]={aid=aid,internalNotice=internalNotice,foreignNotice=foreignNotice,joinNeedLv=joinNeedLv,joinNeedFc=joinNeedFc,joinType=joinType}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("修改工会信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--批准成员加入
--参数：
--int aid 军团id
--int memuid 申请人id
function socketHelper:allianceAccept(aid,memuid,callback)
    local tb={}
    tb["cmd"]="alliance.accept"
    tb["params"]={aid=aid,memuid=memuid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("批准成员加入",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军团信息Get
function socketHelper:allianceGet(aid,updated_at,callback)
    local tb={}
    tb["cmd"]="alliance.get"
    tb["params"]={aid=aid,updated_at=updated_at}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团信息Get",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团邮件
-- int aid 军团id 
-- string subject 标题
-- string content 邮件内容
function socketHelper:allianceMail(aid,subject,content,callback)
    local tb={}
    tb["cmd"]="alliance.mail"
    tb["params"]={aid=aid,subject=subject,content=content}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团邮件",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 军团捐献
-- int aid 军团id 
-- string sid 技能标识（s1,s2.... 如果是军团，直接传字串 alliance）
-- int count 第几次捐献 (当前捐献次数+1)
-- int consumeType 使用资源类型 1是资源，2是金币
-- string rname 捐献用的资源类型（r1-r4，gold）如果是金币代付，需要以此确认使用的资源类型
function socketHelper:allianceDonate(aid,sid,count,consumeType,rname,callback)
    local tb={}
    tb["cmd"]="alliance.donate"
    tb["params"]={aid=aid,sid=sid,count=count,consumeType=consumeType,rname=rname}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团捐献",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 军团事件
-- int page 军团事件页数
function socketHelper:allianceGetevents(page,callback)
    local tb={}
    tb["cmd"]="alliance.getevents"
    tb["params"]={page=page}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团事件",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 获取协防部队兵力
-- uid
-- cronid   部队编号
function socketHelper:troopGethelpdefense(cronid,uid,callback)
    local tb={}
    tb["cmd"]="troop.gethelpdefense"
    tb["params"]={cronid=cronid,uid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取协防部队兵力",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 设置协防部队
-- cmd: troop.sethelpdefense
-- 参数：uid , cronid(部队编号)
function socketHelper:troopSethelpdefense(cronid,uid,callback)
    local tb={}
    tb["cmd"]="troop.sethelpdefense"
    tb["params"]={cronid=cronid,uid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("设置协防部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 签到
-- params addSign 1 如果为1表示补签，否则视为放弃
function socketHelper:userSign(addSign,callback)
    local tb={}
    tb["cmd"]="user.sign"
    tb["params"]={addSign=addSign}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("签到",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 领取累积签到奖励
function socketHelper:userSignaward(callback)
    local tb={}
    tb["cmd"]="user.signaward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取累积签到奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getActivityList(callback,isShowLoading)
    local tb={}
    tb["cmd"]="active.list"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("活动配置list",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end
-- 军团副本列表
function socketHelper:achallengeGet(callback)
    local tb={}
    tb["cmd"]="achallenge.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团副本列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activityFinished(type,callback)
    local tb={}
    tb["cmd"]="active.finish"
    tb["params"]={aname = type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
    
end
-- 军团副本关卡
-- minsid 起始关卡id
-- maxsid 最末关卡id
function socketHelper:achallengeList(minsid,maxsid,callback)
    local tb={}
    tb["cmd"]="achallenge.list"
    tb["params"]={minsid=minsid,maxsid=maxsid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团副本关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getNoteList(callback,appID)
    local tb={}
    tb["cmd"]="notice.list"
    tb["params"]={appid=appID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:noteRead(nid,callback)
    local tb={}
    tb["cmd"]="notice.read"
    tb["params"]={nid = nid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 坦克抽奖活动
-- int action  1/2 1表示抽奖，2表示改装
-- int part    part 1/2 两种碎片
-- int num     抽奖次数
function socketHelper:activeMoscowgambling(action,part,num,callback)
    local tb={}
    tb["cmd"]="active.moscowgambling"
    tb["params"]={action=action,part=part,num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("坦克抽奖活动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
function socketHelper:activeMoscowgamblingGai(action,part,num,callback)
    local tb = {}
    tb["cmd"]="active.moscowgamblinggai"
    tb["params"]={action=action,part=part,num=num}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("莫斯科的赌局改，",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 军团副本关卡领奖
-- sid 关卡id
function socketHelper:achallengeGetreward(sid,callback)
    local tb={}
    tb["cmd"]="achallenge.getreward"
    tb["params"]={sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团副本关卡领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团副本战斗
function socketHelper:achallengeBattle(data,callback)
    local tb={}
    tb["cmd"]="achallenge.battle"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团副本战斗",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getFriendGift(gid,callback)
    local tb={}
    tb["cmd"]="giftbag.dailyfriend"
    tb["params"]={gid=gid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end



function socketHelper:getFbRewardRankList(callback)
    local tb={}
    tb["cmd"]="achallenge.unlockranking"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("冲击副本赢好礼",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:getFbReward(rank,callback)
    local tb={}
    tb["cmd"]="active.fbreward"
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("冲击副本赢好礼领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--序列号 礼包兑换
--参数：int card 卡号
function socketHelper:giftbagGet(card,callback)
    local tb={}
    tb["cmd"]="giftbag.get"
    tb["params"]={card=card}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("礼包兑换",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公告领奖
--nid 公告id
function socketHelper:noticeReward(nid,callback)
    local tb={}
    tb["cmd"]="notice.reward"
    tb["params"]={nid=nid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公告领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:getDayRechargeReward(callback)
    self:sendReq("active.dayrecharge",{},callback)
end

--军备升级
function socketHelper:getDayRechargeForequipReward(callback)
    local tb={}
    tb["cmd"]="active.dayrechargeforequip"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军备升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- todo 开服七日战力大比拼 的后台交互接口
function socketHelper:getFightRankList(sIndex,eIndex,callback)
    local tb={}
    tb["cmd"]="active.fightrank"
    tb["params"]={sIndex = sIndex, eIndex = eIndex}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("开服七日战力大比拼排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:getFightReward(rank,callback)
    local tb={}
    tb["cmd"]="active.fightrankreward"
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("开服七日战力大比拼领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getBaseLevelingReward(level,callback)
    local tb={}
    tb["cmd"]="active.baselevelreward"
    tb["params"]={level=level}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新手冲级送礼领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 幸运转盘
-- 参数：
-- int action 1为抽奖，2为拉取排行列表,3为领取积分奖励（直接领取）
-- int rank 排名领奖名次
function socketHelper:activeWheelfortune(action,callback,rank)
    local tb={}
    tb["cmd"]="active.wheelfortune"
    tb["params"]={action=action,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("幸运转盘",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--真情回馈 抽奖信息
--参数：
--action:reward 
--num:1或是10 抽奖次数
function socketHelper:activeZhenqinghuikui( aCtion,nUm ,callback)
    local tb = {}
    tb["cmd"]="active.zhenqinghuikui"
    tb["params"]={action=aCtion,num=nUm}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("真情回馈 抽奖申请",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--真情回馈 每日刷新免费次数
--参数：
function  socketHelper:activeZhenqinghuikuiRefreshTime(aCtion,callback)
    local tb = {}
    tb["cmd"]="active.zhenqinghuikui"
    tb["params"]={action=aCtion}
    self:addBaseInfo(tb)
    local  requestStr = G_Json.encode(tb)
    print("真情回馈 刷新免费次数",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- --真情回馈 获奖列表
function socketHelper:activeZhenqinghuikuiList( lIst,callback )
    local tb = {}
    tb["cmd"]="active.zhenqinghuikui"
    tb["params"]={action=lIst}
    self:addBaseInfo(tb)
    local  requestStr = G_Json.encode(tb)
    print("真情回馈 获奖列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 坦克轮盘
-- 参数：
-- int action 1为抽奖,2为领取在线时间奖励的抽奖次数,3为查看领奖名单
-- num：1或10 次数
function socketHelper:activeWheelfortune4(action,num,callback,useProp)
    local tb={}
    tb["cmd"]="active.wheelfortune4"
    tb["params"]={action=action,num=num,useProp=useProp}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("坦克轮盘",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 幸运转盘
-- 参数：
-- int action 1为抽奖，2为拉取排行列表,3为领取积分奖励（直接领取）,5十连抽
-- int rank 排名领奖名次
function socketHelper:activeWheelfortune2(action,callback,rank)
    local tb={}
    tb["cmd"]="active.wheelfortune2"
    tb["params"]={action=action,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("幸运转盘2",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 幸运转盘
-- 参数：
-- int action 1为抽奖，2为拉取排行列表,3为领取积分奖励（直接领取）,5十连抽
-- int rank 排名领奖名次
function socketHelper:activeWheelfortune3(action,callback,rank)
    local tb={}
    tb["cmd"]="active.wheelfortune3"
    tb["params"]={action=action,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("转盘之约",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--改名
function socketHelper:userRename(nickname,pic,callback,usep)
    local tb={}
    tb["cmd"]="user.rename"
    tb["params"]={nickname=nickname,pic=pic,usep=usep}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end





function socketHelper:getAllianceLevelList(allianceId,callback)
    local tb={}
    tb["cmd"]="active.alliancelevelrank" -- todo 
    tb["params"]={aid = allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团冲级排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getAllianceLevelReward(rank,callback)
    local tb={}
    tb["cmd"]="active.alliancelevelreward" -- todo 
    tb["params"]={rank = rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团冲级排行榜奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getAllianceFightList(allianceId,callback)
    local tb={}
    tb["cmd"]="active.alliancefightrank" -- todo 
    tb["params"]={aid=allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战力争霸",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getAllianceFightReward(rank, callback)
    local tb={}
    tb["cmd"]="active.alliancefightreward" -- todo 
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战力争霸奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
function socketHelper:getPersonalHonorList(callback)
    local tb={}
    tb["cmd"]="active.personalhonorrank" -- todo 
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人荣誉排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getPersonalHonorReward(rank,callback)
    local tb={}
    tb["cmd"]="active.personalhonorreward" -- todo 
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人荣誉排行榜奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getPersonalCheckPointList(callback)
    local tb={}
    tb["cmd"]="active.personalcheckrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人关卡排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end

function socketHelper:getPersonalCheckPointReward(rank,callback)
    local tb={}
    tb["cmd"]="active.personalcheckreward"
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人关卡排行榜奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getTotalRechargeReward(tp,callback)
    self:sendReq("active.totalrecharge",{tp=tp},callback)
end

function socketHelper:getTotalRecharge2Reward(callback)
    self:sendReq("active.totalrecharge2",{},callback)
end
--获取所有配件的信息
function socketHelper:getAllAccesory(callback,isShowLoading)
    local tb={}
    tb["cmd"]="accessory.list"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--穿配件
--param id: 要穿上的配件的id
function socketHelper:wareAccessory(id,callback)
    local tb={}
    tb["cmd"]="accessory.useaccessory"
    tb["params"]={eid=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--脱配件
--param tankID: 脱下配件的坦克
--param partID: 脱下配件的部位
function socketHelper:takeoffAccessory(tankID,partID,callback)
    local tb={}
    tb["cmd"]="accessory.removeaccessory"
    tb["params"]={type=tankID,ptype=partID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--强化配件
--param tankID: 强化的配件所在的坦克id
--param partID: 强化的配件所在的部位id
--param aID: 如果强化的是背包里面的配件, 那么就传这个id
--param amuletNum: 使用的神符的数目
function socketHelper:upgradeAccessory(tankID,partID,aID,amuletNum,callback)
    local tb={}
    tb["cmd"]="accessory.upgradeaccessory"
    if(tankID~=nil)then
        tb["params"]={type=tankID,ptype=partID}
    else
        tb["params"]={aid=aID}
    end
    if(amuletNum~=nil and amuletNum>0)then
        tb["params"]["use"]=amuletNum
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--param tankID: 精炼的配件所在的坦克id
--param partID: 精炼的配件所在的部位id
--param aID: 如果精炼的是背包里面的配件, 那么就传这个id
--param useAmulet: 是否使用保级符,true or false
function socketHelper:smeltAccesory(tankID,partID,aID,useAmulet,callback)
    local tb={}
    tb["cmd"]="accessory.refineaccessory"
    if(tankID~=nil)then
        tb["params"]={type=tankID,ptype=partID}
    else
        tb["params"]={aid=aID}
    end
    if(useAmulet~=nil and useAmulet==true)then
        tb["params"]["use"]=1
    else
        tb["params"]["use"]=0
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--出售配件
--param type: 1是单个出售, 2是批量出售
--param param: type=1的时候是配件ID, eg: a8668064; type=2的时候是一个品质table, eg: {1,2}
function socketHelper:sellAccessory(type,param,callback)
    local tb={}
    tb["cmd"]="accessory.resolveaccessory"
    if(type==1)then
        tb["params"]={type=type,aid=param}
    else
        tb["params"]={type=type,quality=param}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--出售碎片
--param type: 1是单个出售, 2是批量出售
--param param: type=1的时候是配件ID, eg: a8668064; type=2的时候是一个品质table, eg: {1,2}
function socketHelper:sellAccessoryFragment(type,param,callback)
    local tb={}
    tb["cmd"]="accessory.resolvefragment"
    if(type==1)then
        tb["params"]={type=type,fid=param}
    else
        tb["params"]={type=type,quality=param}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--碎片合成配件
--param id: 要合成的碎片的id
--param useMulti: 是否使用万能碎片
function socketHelper:composeAccessory(id,useMulti,callback)
    local tb={}
    tb["cmd"]="accessory.upgradefragment"
    tb["params"]={fid=id}
    if(useMulti)then
        tb["params"].use=1
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--精英关卡列表
function socketHelper:echallengeList(callback)
    local tb={}
    tb["cmd"]="echallenge.list"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("精英关卡列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 攻打精英关卡
-- 参数：
-- fleetinfo  table 派出的舰队信息 -- [坦克id：数量],[坦克id：数量],...... 如果该位置是空，则用空table {} 占位
-- defender string  s1 关卡id
function socketHelper:echallengeBattle(data,callback)
    local tb={}
    tb["cmd"]="echallenge.battle"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("攻打精英关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 重置精英关卡
function socketHelper:echallengeReset(callback)
    local tb={}
    tb["cmd"]="echallenge.reset"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("重置精英关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 精英关卡扫荡
function socketHelper:echallengeRaid(callback)
    local tb={}
    tb["cmd"]="echallenge.raid"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("精英关卡扫荡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--水晶丰收周活动 active.crystalHarvest
function socketHelper:activeCrystalHarvest(callback)
    local tb={}
    tb["cmd"]="active.crystalharvest"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("水晶丰收周活动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--明日战力暴增领取 user.nextdayreward
function socketHelper:userNextdayReward(callback)
    local tb={}
    tb["cmd"]="user.nextdayreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("明日战力暴增领取",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 配件探索
-- 参数：
-- int action 1为探索，2为拉取排行列表,3为领取积分奖励（直接领取）4获取奖励池配置
-- int num 探索：1为1次，10为10次
function socketHelper:activeEquipsearch(action,callback,num,rank)
    local tb={}
    tb["cmd"]="active.equipsearch"
    tb["params"]={action=action,num=num,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件探索",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--卡夫卡秘密 配置3  "params":{"activeName":"equipSearchII","dtype":1}}
function socketHelper:activeTreasureOfKafukaRecord(callback)
    local tb = {}
    tb["cmd"]="active.getrecordlist"
    tb["params"]={activeName="equipSearchII",dtype=1}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("卡夫卡的秘密—配置3",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 充值返利
function socketHelper:activeRechargerebate(tp,callback)
    local tb={}
    tb["cmd"]="active.rechargerebate"
    tb["params"]={tp=tp}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("充值返利",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 军团弹劾 alliance.impeach
function socketHelper:allianceImpeach(memuid,aid,callback)
    local tb={}
    tb["cmd"]="alliance.impeach"
    tb["params"]={memuid=memuid,aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团弹劾",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团晋升 alliance.promotion
function socketHelper:alliancePromotion(role,aid,callback)
    local tb={}
    tb["cmd"]="alliance.promotion"
    tb["params"]={role=role,aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团晋升",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 巨兽再现活动
-- int action   1/2 1表示抽奖，2表示改装
-- int part     part 1/2 两种碎片
-- int num      抽奖次数
-- int usePoint 1为使用分数抽奖
function socketHelper:activeMonsterComeback(action,part,num,callback,usePoint)
    local tb={}
    tb["cmd"]="active.monstercomeback"
    tb["params"]={action=action,part=part,num=num,usePoint=usePoint}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("巨兽再现活动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activeReturnInit(callback)
    local tb={}
    tb["cmd"]="active.olduserreturn"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activeReturnGetReward(type,callback)
    local tb={}
    tb["cmd"]="active.olduserreturnreward"
    tb["params"]={tid=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activeAccessoryUpgradeBuy(callback)
    local tb={}
    tb["cmd"]="active.accessoryevolution"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activeAllianceDonateGetList(paramAid,callback)
    local tb={}
    tb["cmd"]="active.alliancedonaterank"
    tb["params"]={aid=paramAid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activeAllianceDonateGetReward(paramRank,callback)
    local tb={}
    tb["cmd"]="active.alliancedonatereward"
    tb["params"]={rank=paramRank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每档充值双倍的接口
--param paramAction: 要进行什么操作, 1是初始化数据, 2是领奖
--param id: 要领取的档次id, 格式是"p"+购买的金币数
function socketHelper:getRechargeDouble(paramAction,id,callback)
    local tb={}
    tb["cmd"]="active.rechargedouble"
    tb["params"]={action=paramAction}
    if(id)then
        tb["params"]["cost"]=id
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每档充值双倍的接口
function socketHelper:getRechargeFight(callback)
    local tb={}
    tb["cmd"]="active.rechargefight"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 成长计划：购买成长计划
function socketHelper:buyGrowingPlan(callback)
    local tb={}
    tb["cmd"]="user.buygrow"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买成长计划",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取军团的报名时间信息
function socketHelper:allianceWarGetSignUp(callback)
    local tb={}
    tb["cmd"]="alliance.getsignup"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取军团的报名和占领信息
--param paramAid: 军团的ID
function socketHelper:allianceWarGetInfo(paramAid,callback)
    local tb={}
    tb["cmd"]="alliance.getapply"
    tb["params"]={aid=paramAid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取某个城市的军团战信息
--param cityID: 要获取信息的城市ID
function socketHelper:allianceWarGetCityInfo(paramAid,cityID,callback)
    local tb={}
    tb["cmd"]="alliance.applyrank"
    tb["params"]={aid=paramAid,areaid=cityID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--报名军团据点战
--param paramAid: 报名的军团ID
--param funds: 报名投拍的军团资金数
--param cityID: 投标的城市ID
function socketHelper:allianceWarSignUp(paramAid,funds,cityID,callback)
    local tb={}
    tb["cmd"]="alliance.apply"
    tb["params"]={aid=paramAid,point=funds,areaid=cityID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军团战，参战
--param paramAid: 参战玩家的军团ID
function socketHelper:allianceWarJoinBattle(paramAid,callback)
    local tb={}
    tb["cmd"]="alliance.joinline"
    tb["params"]={aid=paramAid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 成长计划：领取奖励
-- 参数：level:领取奖励所需的玩家等级
function socketHelper:growingPlanReward(lv,callback)
    local tb={}
    tb["cmd"]="user.growreward"
    tb["params"]={level=lv}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("成长计划：领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战购买BUFF
function socketHelper:alliancewarBuybuff(buff,callback)
    local tb={}
    tb["cmd"]="alliancewar.buybuff"
    tb["params"]={buff=buff}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战购买BUFF",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战重新集结 placeId 小地点 [1-9] postionId 大战场 [1-8]
function socketHelper:alliancewarRegroup(placeId,positionId,callback)
    local tb={}
    tb["cmd"]="alliancewar.regroup"
    tb["params"]={placeId=placeId,positionId=positionId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战重新集结",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战获取战场信息 positionId 大战场 [1-8]
function socketHelper:alliancewarGet(positionId,callback)
    local tb={}
    tb["cmd"]="alliancewar.get"
    tb["params"]={positionId=positionId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战获取战场信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战战斗 placeId 小地点 [1-9] positionId 大战场 [1-8] useGem 是否直接金币直接战斗 fleetinfo 部队信息，与其它战斗格式一样
function socketHelper:alliancewarBattle(placeId,positionId,useGem,fleetinfo,callback,hero)
    local tb={}
    tb["cmd"]="alliancewar.battle"
    tb["params"]={placeId=placeId,positionId=positionId,useGem=useGem,fleetinfo=fleetinfo,hero=hero}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战斗",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战成员列表
-- 参数：aid：军团id
function socketHelper:allianceGetqueue(aid,callback)
    local tb={}
    tb["cmd"]="alliance.getqueue"
    tb["params"]={aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战成员列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战上下阵
-- 参数：aid：军团id，memuid：成员uid，type：1上阵 2下阵，q：位置 q15
function socketHelper:allianceUpdatequeue(aid,memuid,type,q,callback)
    local tb={}
    tb["cmd"]="alliance.updatequeue"
    tb["params"]={aid=aid,memuid=memuid,type=type,q=q}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战上下阵",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战加速集结
function socketHelper:alliancewarBuycdtime(callback)
    local tb={}
    tb["cmd"]="alliancewar.buycdtime"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战加速集结",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团战10秒请求
function socketHelper:alliancewarGetwarpoint(positionId,callback,isShowLoading)
    local tb={}
    tb["cmd"]="alliancewar.getwarpoint"
    tb["params"]={positionId=positionId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战10秒请求",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end


-- 军团战报
function socketHelper:allianceGetbattlelog(warid,type,aid,uid,minTs,maxTs,callback)
    local tb={}
    tb["cmd"]="alliance.getbattlelog"
    tb["params"]={warid=warid,type=type,aid=aid,uid=uid,minTs=minTs,maxTs=maxTs}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取军团商店的商店数据
--param type: 类型, 1为获取个人商店的数据, 2为获取全军团珍品的数据
function socketHelper:allianceShopGetData(paramType,callback)
    local tb={}
    tb["cmd"]="alliance.getshop"
    tb["params"]={type=paramType}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 配件探索II期
-- 参数：
-- int action 1为探索，2为拉取排行列表,3为领取积分奖励（直接领取）
-- int num 探索：1为1次，10为10次
function socketHelper:activeEquipsearchII(action,callback,num,rank)
    local tb={}
    tb["cmd"]="active.equipsearchii"
    tb["params"]={action=action,num=num,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件探索",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--购买军团商店的商品
--param type: 类型, 1为购买个人商品, 2为购买全军团珍品
--param id: 要购买的商品ID
--param index: 因为军团珍品有可能刷出两件相同的商品来，所以需要另外一个字段来区分一下
function socketHelper:allianceShopBuyItem(paramType,paramID,index,callback,num)
    local tb={}
    tb["cmd"]="alliance.buyshop"
    tb["params"]={type=paramType,id=paramID, num=num}
    if(index)then
        tb["params"].slot=index
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 收获日军团战活动获取数据
function socketHelper:activeHarvestday(callback)
    local tb={}
    tb["cmd"]="active.harvestday"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("收获日数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 收获日军团战活动领奖
function socketHelper:activeHarvestdayReward(rank,join,win,callback)
    local tb={}
    tb["cmd"]="active.harvestdayreward"
    tb["params"]={rank=rank,join=join,win=win}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("收获日领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 钢铁之心领奖
--method,1主基地等级,2玩家等级,3配件,4军团副本,5关卡星星,6科技任务,7坦克任务
function socketHelper:activeHeartofironReward(method,callback)
    local tb={}
    tb["cmd"]="active.heartofironreward"
    tb["params"]={method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("钢铁之心领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 基金计划充值奖励
function socketHelper:activeUserfund(callback)
    local tb={}
    tb["cmd"]="active.userfund"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("基金计划充值奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 基金计划额外返还奖励
function socketHelper:activeUserfundreward(callback)
    local tb={}
    tb["cmd"]="active.userfundreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("基金计划返还奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getOnlinePackage(cd,callback)
    local tb={}
    tb["cmd"]="user.onlinereward"
    tb["params"]={cd = cd}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取在线礼包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:activeTenDaysReward(day,callback)
    local tb={}
    tb["cmd"]="active.tendayslogin"
    tb["params"]={day=day}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getVipActionReward(total,num,callback)
    local tb={}
    tb["cmd"]="active.vipactionreward"
    tb["params"]={total=total,num=num} --total== 1 代表领取累计充值的奖励，0代表领取每日充值的奖励 num 代表领取的是每日充值的第几档奖励
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("vip总动员领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 投资计划领取奖励
function socketHelper:activeInvestplan(callback)
    local tb={}
    tb["cmd"]="active.investplan"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("投资计划领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 勤劳致富获取排行榜 "rid":"r1" "r2" "r3" "r4" "gold"
function socketHelper:activeHardgetrichrank(rid,callback)
    local tb={}
    tb["cmd"]="active.hardgetrichrank"
    tb["params"]={rid=rid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("勤劳致富获取排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--领取个人目标奖励请求串 "rid":"r1","method":1
function socketHelper:activeHardgetrich(rid,method,callback)
    local tb={}
    tb["cmd"]="active.hardgetrich"
    tb["params"]={rid=rid,method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取个人目标奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--领取排行榜奖励
function socketHelper:activeHardgetrichRank(rid,rank,callback)
    local tb={}
    tb["cmd"]="active.hardgetrich"
    tb["params"]={rid=rid,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取排行榜奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--获取用户采集量
function socketHelper:activeGethardgetrich(callback)
    local tb={}
    tb["cmd"]="active.gethardgetrich"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取用户采集量",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--获取自己军事演习数据
function socketHelper:militaryGet(callback)
    local tb={}
    tb["cmd"]="military.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取自己军事演习数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--设置军事演习部队镜像
function socketHelper:militarySettroops(fleetinfo,callback,hero,equip,planePos,sequipSkill,at)
    local tb={}
    tb["cmd"]="military.settroops"
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=planePos,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_JSYX)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("设置军事演习部队镜像",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--获取军事演习前100的排行榜
function socketHelper:militaryRanklist(callback)
    local tb={}
    tb["cmd"]="military.ranklist"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取军事演习前100的排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军事演习购买时间和购买攻击次数 buy =1 是购买时间  =2 是购买次数
function socketHelper:militaryBuy(buy,callback)
    local tb={}
    tb["cmd"]="military.buy"
    tb["params"]={buy=buy}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习购买时间和购买攻击次数",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--领取开服献礼的免费礼品（水晶）或 获取开服献礼的折扣信息
function socketHelper:getOpenGift(callback,action)--action: 为1的时候是请求今日可购买物品，为2时领取赠送的水晶
    local tb={}
    tb["cmd"]="active.opengift"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    if action == 1 then
       print("获取开服献礼的折扣信息",requestStr)
    elseif action == 2 then
       print("领取开服献礼的免费礼品（水晶）",requestStr)
    end
    
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军事演习攻击
function socketHelper:militaryBattle(rank,callback)
    local tb={}
    tb["cmd"]="military.battle"
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习攻击",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--飓风来袭活动
--param action: 操作类型，1为抽奖 2为合成坦克 3为购买碎片
--param data: 要传给后台的参数，是一个table
function socketHelper:activeStormRocket(action,data,callback)
    data["action"]=action
    self:sendReq("active.stormrocket", data, callback)
end

--军事演习领取排名奖励
function socketHelper:militaryGetreward(callback)
    local tb={}
    tb["cmd"]="military.getreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习领取排名奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军事演习战报列表
function socketHelper:militaryGetlog(mineid,maxeid,isPage,callback,ifShowLoading,content)
    local tb={}
    tb["cmd"]="military.getlog"
    tb["params"]={mineid=mineid,maxeid=maxeid,content=content}
    if isPage~=nil then
        tb["params"].isPage=isPage
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习战报列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],ifShowLoading)
end

-- 军事演习战报优化后单独请求content
function socketHelper:militaryGetContent(eid,callback)
    local tb={}
    tb["cmd"]="military.report"
    tb["params"]={eid=eid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习 战报content",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军事演习读战报
function socketHelper:militaryRead(eid,callback)
    local tb={}
    tb["cmd"]="military.read"
    tb["params"]={eid=eid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习读战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军事演习战报全部设置为已读
function socketHelper:militaryReadAll(callback)
    local tb={}
    tb["cmd"]="military.readAll"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习战报全部设置为已读",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军事演习幸运榜
function socketHelper:militaryGetluckrank(callback)
    local tb={}
    tb["cmd"]="military.getluckrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习幸运榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军事演习删除战报
function socketHelper:militaryDelete(eid,callback)
    local tb={}
    tb["cmd"]="military.delete"
    if eid then
        tb["params"]={eid=eid}--删除单个战报
    else
        tb["params"]={del=1}--删除全部战报
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事演习删除战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--评价给礼包
function socketHelper:userEvaluate(callback)
    local tb={}
    tb["cmd"]="user.evaluate"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("评价给礼包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:buyGrabRedBox(callback)
    local tb={}
    tb["cmd"]="active.buyredbag"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买抢红包宝箱",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:getRedInformation(redid, callback)
    local tb={}
    tb["cmd"]="active.grabredbaglog"
    tb["params"]={redid=redid} -- id 红包id
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取红包详细信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:grabRed(redid, callback)
    local tb={}
    tb["cmd"]="active.grabredbag"
    tb["params"]={redid=redid} -- id 红包id
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("抢红包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end



function socketHelper:getArmsRaceRecode(callback)
    local tb={}
    tb["cmd"]="active.getarmsracelog"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取军备竞赛的领奖记录信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getArmsRaceReward(rid,callback)
    local tb={}
    tb["cmd"]="active.getarmsracereward"
    tb["params"]={rid=rid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取军备竞赛的领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getSlotMachineReward(free,num, callback)
    local tb={}
    tb["cmd"]="active.soltmachine"
    tb["params"]={free=free,num=num} -- num 代表是否选择了倍数设置
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("老虎机抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getSlotMachine2Reward(free,num, callback)
    local tb={}
    tb["cmd"]="active.soltmachine2"
    tb["params"]={free=free,num=num} -- num 代表是否选择了倍数设置
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("老虎机2抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getSlotMachineCommonReward(free,num, callback)
    local tb={}
    tb["cmd"]="active.soltmachine3"
    tb["params"]={free=free,num=num} -- num 代表是否选择了倍数设置
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("老虎机3-8抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 得到分享列表（有福同享）
function socketHelper:getShareHappinessList(callback)
    local tb={}
    tb["cmd"]="active.sharehappiness"
    tb["params"]={action="getList"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("得到有福同享活动的分享列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 领取礼包（有福同享）
function socketHelper:getShareHappinessAllGifts(callback)
    local tb={}
    tb["cmd"]="active.sharehappiness"
    tb["params"]={action="getShare"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取有福同享活动的所有礼包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--facebook相关的操作
--param action: "user"表示领取Facebook用户登录奖励, "invitation"表示获取游戏好友数目的奖励, "dailyFirst"表示获取每日邀请好友奖励, "facebookUserinfo"表示获取某个Facebook账号的领奖信息
--param index: 要领取的是哪一档的奖励, 只有在action为invitation的时候有用
--param facebookID: 玩家的Facebook ID, 领奖还有获取领奖信息的时候要用
function socketHelper:getFacebookReward(action,index,facebookID,callback)
    local tb={}
    tb["cmd"]="user.facebook"
    tb["params"]={action=action}
    if(action=="invitation")then
        tb["params"]["category"]=index
    end
    if(facebookID)then
        tb["params"]["facebookid"]=facebookID
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--坚守阵地领奖
function socketHelper:activeHoldground(num,callback)
    local tb={}
    tb["cmd"]="active.holdground"
    tb["params"]={num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("坚守阵地领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--秘宝探寻拼合
function socketHelper:miBaoPinHe(callback)
    local tb={}
    tb["cmd"]="active.mibao"
    tb["params"]={action="getOldMap"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("秘宝探寻拼合",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--
--军团资金招募
function socketHelper:activeFundsRecruit(str,callback)
    local tb={}
    tb["cmd"]="active.fundsrecruit"
    tb["params"]={action=str}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("资金招募",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--月卡领奖
function socketHelper:getMonthlyCardReward(callback)
    local tb={}
    tb["cmd"]="user.mcreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:continueRechargeRevise(day,callback)
    local tb={}
    tb["cmd"]="active.continuerecharge"
    tb["params"]={action="modify",day=day}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("连续充值送礼-修改充值记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
function socketHelper:getContinueRechargeReward(callback)
    local tb={}
    tb["cmd"]="active.continuerecharge"
    tb["params"]={action="getReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("连续充值送礼",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--满载而归领取奖励
function socketHelper:activeRewardingBack(callback)
    local tb={}
    tb["cmd"]="active.rewardingback"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("满载而归",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:getLevelingReward(action,callback)
    local tb={}
    tb["cmd"]="active.leveling"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("冲级三重奏领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getLeveling2Reward(action,callback)
    local tb={}
    tb["cmd"]="active.leveling2"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("冲级三重奏领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--首次加入军团领奖
function socketHelper:allianceOncereward(callback)
    local tb={}
    tb["cmd"]="alliance.oncereward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("首次加入军团领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--新兵军饷领奖
function socketHelper:activeHoldground1(num,callback)
    local tb={}
    tb["cmd"]="active.holdground1"
    tb["params"]={num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新兵军饷领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--中秋狂欢开宝箱
function socketHelper:activeAutumnCarnivalOpen(bid,callback)
    local tb={}
    tb["cmd"]="active.autumncarnival"
    tb["params"]={bid=bid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("中秋狂欢开宝箱",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:callsRecharge(phoneNum,callback)
    local tb={}
    tb["cmd"]="active.calls"
    tb["params"]={phoneNum=phoneNum}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("战地通讯充值",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:getCallsStatus(tradeId,callback)
    local tb={}
    tb["cmd"]="active.calls"
    tb["params"]={tradeId=tradeId,action="search"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获得战地通讯的订单状态",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- num 兑换次数 1还是10
function socketHelper:getNewTechReward(action, pid, num,callback)
    local tb={}
    tb["cmd"]="active.newtech"
    tb["params"]={action=action, pid = pid, num = num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("技术革新兑换奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--邮件领奖
function socketHelper:mailReward(mid,callback)
    local tb={}
    tb["cmd"]="mail.reward"
    tb["params"]={mid=mid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("邮件领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--共和国之辉 组装坦克
function socketHelper:activeRepublicHuiCompose(callback)
    local tb={}
    tb["cmd"]="active.republichui"
    tb["params"]={action="combine"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("共和国之辉 组装坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--共和国之辉 抽奖
function socketHelper:activityRepublicHuiReward(type,callback)
    local tb={}
    tb["cmd"]="active.republichui"
    tb["params"]={action="rand",type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("共和国之辉 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--国庆攻势 随机抽取限时售卖道具
function socketHelper:activityNationalCampaignProp(callback)
    local tb={}
    tb["cmd"]="active.nationalcampaign"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("国庆攻势 随机抽取限时售卖道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--关卡领取奖励
-- sid 章节 
-- category 领取奖励类型 取值范围1-3对应配置里的每章第1-3个的奖励
function socketHelper:challengeGetreward(sid,category,callback)
    local tb={}
    tb["cmd"]="challenge.getreward"
    tb["params"]={sid=sid,category=category}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("关卡领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--已经领取的奖励列表
function socketHelper:challengeRewardlist(callback)
    local tb={}
    tb["cmd"]="challenge.rewardlist"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("已经领取的奖励列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

----------个人跨服战-----------
--个人跨服战设置部队
--line：1，2，3场次部队 fleetinfo：部队
function socketHelper:crossSetInfo(line,fleetinfo,aName,hero,clear,callback,equip,plane,sequipSkill,at)
    local tb={}
    tb["cmd"]="cross.setinfo"
    local troopsTb={line=line,fleetinfo=fleetinfo,aName=aName,hero=hero,clear=clear,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb,G_FIGHT_TYPE_GRKFZ1-1+line)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人跨服战设置部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--个人跨服战获取设置的部队
function socketHelper:crossGetInfo(callback)
    local tb={}
    tb["cmd"]="cross.getinfo"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人跨服战部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--个人跨服战初始化数据
function socketHelper:crossInit(callback)
    local tb={}
    tb["cmd"]="cross.crossinit"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人跨服战初始化数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--个人跨服战获取赛程表
function socketHelper:crossSchedule(callback)
    local tb={}
    tb["cmd"]="cross.schedule"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人跨服战获取赛程表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--个人跨服战献花
-- matchId，本期跨服战id "matchId":"4278_1"
-- detailId，matchId_分组赛or淘汰赛_第几轮_胜者组or败者组_a or b or c..... "detailId":"4278_1_1_1_1_a"
-- joinUser，参赛用户Id
function socketHelper:crossBet(matchId,detailId,joinUser,callback)
    local tb={}
    tb["cmd"]="cross.bet"
    tb["params"]={matchId=matchId,detailId=detailId,joinUser=joinUser}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人跨服战献花",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--领取押注奖励
-- matchId，本期跨服战id "matchId":"4278_1"
-- detailId，matchId_分组赛or淘汰赛_第几轮_胜者组or败者组_a or b or c..... "detailId":"4278_1_1_1_1_a"
function socketHelper:crossGetbetreward(matchId,detailId,callback)
    local tb={}
    tb["cmd"]="cross.getbetreward"
    tb["params"]={matchId=matchId,detailId=detailId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取押注奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--购买物品
-- matchId，本期跨服战id "matchId":"4278_1"
-- sType，"pShopItems" or aShopItems 普通商店或者精品商店
-- tId，对应配置表的下标Id
function socketHelper:crossBuy(matchId,sType,tId,callback)
    local tb={}
    tb["cmd"]="cross.buy"
    tb["params"]={matchId=matchId,sType=sType,tId=tId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买物品",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--积分明细记录
-- matchId，本期跨服战id "matchId":"4278_1"
-- sType，"pShopItems" or aShopItems 普通商店或者精品商店
-- tId，对应配置表的下标Id
function socketHelper:crossRecord(callback)
    local tb={}
    tb["cmd"]="cross.record"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("积分明细记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--战斗记录
-- bid 比赛Id
-- round 0小组赛的   1-7 淘汰赛
-- group 胜者组 or 败者组
-- pos  每轮的第几场 a b c d
-- inning 三局比赛的第几场
function socketHelper:crossReport(bid,round,group,pos,inning,callback)
    local tb={}
    tb["cmd"]="cross.report"
    tb["params"]={bid=bid,round=round,group=group,pos=pos,inning=inning}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("战斗记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--跨服战排行榜
function socketHelper:crossRanking(callback)
    local tb={}
    tb["cmd"]="cross.ranking"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服战排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--跨服战排行榜奖励
function socketHelper:crossGetrankingreward(callback)
    local tb={}
    tb["cmd"]="cross.getrankingreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服战排行榜奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
----------个人跨服战-----------

--定制化抽奖 抽奖
function socketHelper:activityCustomLottery(callback)
    local tb={}
    tb["cmd"]="active.customlottery"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("定制化抽奖 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--定制化抽奖 抽奖
function socketHelper:activityCustomTenLottery(callback)
    local tb={}
    tb["cmd"]="active.customlottery"
    tb["params"]={action=2}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("定制化抽奖 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--定制化抽奖 获取已抽到的奖励
function socketHelper:activityCustomLotteryList(callback)
    local tb={}
    tb["cmd"]="active.customlottery"
    tb["params"]={action="getlist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("定制化抽奖 获取已抽到的奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--改装计划抽奖
function socketHelper:activityRefitPlanReward(num,free,callback)
    local tb={}
    tb["cmd"]="active.refitplant99"
    tb["params"]={action="getReward",num=num,free=free}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改装计划抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end




--万圣节门后有鬼 初始化活动数据
function socketHelper:activityDoorGhostGetReward(callback)
    local tb={}
    tb["cmd"]="active.doorget"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("万圣节门后有鬼 初始化活动数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--万圣节门后有鬼 重置活动数据
function socketHelper:activityDoorGhostRefresh(method,callback)
    local tb={}
    tb["cmd"]="active.doorref"
    tb["params"]={method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("万圣节门后有鬼 重置活动数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--万圣节门后有鬼 开门抓鬼
function socketHelper:activityDoorGhostOpenDoor(door,callback)
    local tb={}
    tb["cmd"]="active.doorlottery"
    tb["params"]={door=door}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("万圣节门后有鬼 开门抓鬼",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--万圣节门后有鬼 领取奖励
function socketHelper:activityDoorGhostReward(callback)
    local tb={}
    tb["cmd"]="active.doorreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("万圣节门后有鬼 领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--改装计划改装坦克
function socketHelper:activityRefitPlanTank(num,aid,callback)
    local tb={}
    tb["cmd"]="active.refitplant99"
    tb["params"]={action="upgrade",num=num,aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改装计划抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--脱光行动活动 每日领取奖励
function socketHelper:activitySinglesDailyReward(callback)
    local tb={}
    tb["cmd"]="active.singles"
    tb["params"]={action="daily"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("脱光行动活动 每日领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--脱光行动活动 抽奖
function socketHelper:activitySinglesLotteryReward(num,callback)
    local tb={}
    tb["cmd"]="active.singles"
    tb["params"]={action="rank",num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改装计划抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--脱光行动活动 商店兑换奖励
function socketHelper:activitySinglesShop(id,callback)
    local tb={}
    tb["cmd"]="active.singles"
    tb["params"]={action="shop",item=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改装计划抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end



--添加玩家到每日的黑名单，隔天清空
function socketHelper:userAddblack(uid,callback)
    local tb={}
    tb["cmd"]="user.addblack"
    tb["params"]={uid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("添加玩家到每日黑名单",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--感恩节活动 鸡动部队 抽奖
function socketHelper:activityJidongbuduiLottery(callback)
    local tb={}
    tb["cmd"]="active.jidongbudui"
    tb["params"]={action="rank"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("感恩节活动 鸡动部队 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--摧枯拉朽活动 领取军功奖励
function socketHelper:activityCuikulaxiuPointReward(id,callback)
    local tb={}
    tb["cmd"]="active.cuikulaxiu"
    tb["params"]={action="getPointReward",item=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("摧枯拉朽活动 领取军功奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--感恩节活动 鸡动部队 兑换坦克
function socketHelper:activityJidongbuduiExchangeTank(num,callback)
    local tb={}
    tb["cmd"]="active.jidongbudui"
    tb["params"]={action="combine",num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("感恩节活动 鸡动部队 兑换坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--摧枯拉朽活动 获取排行榜List
function socketHelper:activityCuikulaxiuList(callback)
    local tb={}
    tb["cmd"]="active.cuikulaxiu"
    tb["params"]={action="getRankList"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("摧枯拉朽活动 获取排行榜List",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--摧枯拉朽活动 领取排行奖励
function socketHelper:activityCuikulaxiuRankReward(callback)
    local tb={}
    tb["cmd"]="active.cuikulaxiu"
    tb["params"]={action="getRankReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("摧枯拉朽活动 领取排行奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end



--感恩节活动 鸡动部队 兑换其他道具
function socketHelper:activityJidongbuduiExchangeOthers(index,callback)
    local tb={}
    tb["cmd"]="active.jidongbudui"
    tb["params"]={action="other",index=index}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("感恩节活动 鸡动部队 兑换其他道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--感恩节活动 鸡动部队 得到剩余的全服坦克数量
function socketHelper:activityJidongbuduiServerLeftTank(callback)
    local tb={}
    tb["cmd"]="active.jidongbudui"
    tb["params"]={action="getTotal"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("感恩节活动 鸡动部队 兑换其他道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--百服大礼 领取金币奖励
-- function socketHelper:activityBaifudaliRecGold(callback)
--     local tb={}
--     tb["cmd"]="active.baifudali"
--     tb["params"]={action="getreward"}
--     self:addBaseInfo(tb)
--     local requestStr=G_Json.encode(tb)
--     print("百服大礼 领取金币奖励",requestStr)
--     self:sendRequest(requestStr,callback,tb["cmd"])
-- end
--军功排行榜
function socketHelper:userGetnewranklist(callback)
    local tb={}
    tb["cmd"]="user.getnewranklist"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军功排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--废墟探索 探索
function socketHelper:activityFeixutansuoTansuo(num,callback)
    local tb={}
    tb["cmd"]="active.feixutansuo"
    tb["params"]={action="getreward",num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("废墟探索 探索",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--百服大礼 领取每日奖励
-- function socketHelper:activityBaifudaliRecReward(callback)
--    local tb={}
--     tb["cmd"]="active.baifudali"
--     tb["params"]={action="dailyreward"}
--     self:addBaseInfo(tb)
--     local requestStr=G_Json.encode(tb)
--     print("百服大礼 领取每日奖励",requestStr)
--     self:sendRequest(requestStr,callback,tb["cmd"])
-- end

--获取英雄列表
function socketHelper:heroGetlist(callback)
    local tb={}
    tb["cmd"]="hero.getlist"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取英雄列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--废墟探索 改装坦克
function socketHelper:activityFeixutansuoRefitTank(num,aid,callback)
    local tb={}
    tb["cmd"]="active.feixutansuo"
    tb["params"]={action="upgrade",num=num,aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("废墟探索 改装坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--废墟探索 获取奖励列表
function socketHelper:activityFeixutansuoRewardList(callback)
    local tb={}
    tb["cmd"]="active.feixutansuo"
    tb["params"]={action="getlist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("废墟探索 获取奖励列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--引导添加英雄 hid:哪个引导 1，2
function socketHelper:heroAddhero(hid,callback)
    local tb={}
    tb["cmd"]="hero.addhero"
    tb["params"]={hid=hid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("引导添加英雄",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--英雄进阶 hid:英雄id
function socketHelper:heroAdvance(hid,callback)
    local tb={}
    tb["cmd"]="hero.advance"
    tb["params"]={hid=hid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("英雄进阶",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--英雄合成 hid:英雄id
function socketHelper:heroFusion(hid,callback)
    local tb={}
    tb["cmd"]="hero.fusion"
    tb["params"]={hid=hid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("英雄合成",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end

--英雄技能升级 hid:英雄id sid：s1001
function socketHelper:heroUpgradeskill(hid,sid,callback)
    local tb={}
    tb["cmd"]="hero.upgradeskill"
    tb["params"]={hid=hid,sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("英雄技能升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--英雄抽奖 method:方式1:普通 2：高级 如果有free=1 则为高级免费
function socketHelper:heroLottery(method,free,callback)
    local tb={}
    tb["cmd"]="hero.lottery"
    tb["params"]={method=method,free=free}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("英雄抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--英雄十连抽
function socketHelper:heroTenlottery(callback)
    local tb={}
    tb["cmd"]="hero.tenlottery"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("英雄十连抽",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--英雄升级
function socketHelper:heroUpgrade(hid,pid,count,callback)
    local tb={}
    tb["cmd"]="hero.upgrade"
    tb["params"]={hid=hid,pid=pid,count=count}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("英雄升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--刷新vip user.refvip
function socketHelper:userefvip(callback)
    local tb={}
    tb["cmd"]="user.refvip"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("刷新vip",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取好友列表
function socketHelper:friendsList(callback)
    local tb={}
    tb["cmd"]="friends.list"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取好友列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军团跨服战初始化数据
--param ref: 是否需要刷新
function socketHelper:acrossInit(ref,callback)
    local tb={}
    tb["cmd"]="across.crossinit"
    if(ref==nil)then
        ref=0
    end
    tb["params"]={ref=ref}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战初始化数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--添加好友（uid 好友玩家ID）
function socketHelper:friendsAdd(name,uid,callback)
    local tb={}
    tb["cmd"]="friends.add"
    tb["params"]={name=name,uid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("添加好友",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--军团跨服战报名
function socketHelper:acrossApply(method,callback)
    local tb={}
    tb["cmd"]="across.apply"
    tb["params"]={method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战报名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--删除好友
function socketHelper:friendsDel(name,uid,callback)
    local tb={}
    tb["cmd"]="friends.del"
    tb["params"]={name=name,uid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("删除好友",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--搜索好友
function socketHelper:friendsSearch(name,callback)
    local tb={}
    tb["cmd"]="friends.search"
    tb["params"]={name=name}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("搜索好友",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end






--狂怒之师 抽奖
function socketHelper:activityKuangnuzhishiLottery(num,callback)
    local tb={}
    tb["cmd"]="active.kuangnuzhishi"
    tb["params"]={action="getReward",num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("狂怒之师 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--狂怒之师 排行榜
function socketHelper:activityKuangnuzhishiRankList(callback)
    local tb={}
    tb["cmd"]="active.kuangnuzhishi"
    tb["params"]={action="getlist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("狂怒之师 排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--狂怒之师 领取排行榜奖励
function socketHelper:activityKuangnuzhishiRankReward(callback)
   local tb={}
    tb["cmd"]="active.kuangnuzhishi"
    tb["params"]={action="getRankReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("狂怒之师 领取排行榜奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--真情回馈 坦克轮盘 （飞流）
function socketHelper:activityZhenqinghuikui( callback )
    local tb={}
    tb["cmd"]="active.zhenqinghuikui"
    --tb["params"]={action=""}

    local requestStr = G_Json.encode(tb)
    print("真情回馈 坦克轮盘（飞流）",requestStr)
    self.sendRequest(requestStr,callback,tb["cmd"])
end


--圣诞宝藏 获取奖励List
function socketHelper:activityShengdanbaozangRewardList(callback)
   local tb={}
    tb["cmd"]="active.shengdanbaozang"
    tb["params"]={action="list"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞宝藏 获取奖励List",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞宝藏 单次挖掘付费
function socketHelper:activityShengdanbaozangCost(callback)
   local tb={}
    tb["cmd"]="active.shengdanbaozang"
    tb["params"]={action="pay"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞宝藏 单次挖掘付费",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞宝藏 单次挖掘
function socketHelper:activityShengdanbaozangLotteryOne(num,callback)
   local tb={}
    tb["cmd"]="active.shengdanbaozang"
    tb["params"]={action="rand",category=1,num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞宝藏 单次挖掘",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞宝藏 全部挖掘
function socketHelper:activityShengdanbaozangLotteryAll(callback)
   local tb={}
    tb["cmd"]="active.shengdanbaozang"
    tb["params"]={action="rand",category=2}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞宝藏 全部挖掘",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞宝藏 放弃挖宝
function socketHelper:activityShengdanbaozangGiveUp(callback)
   local tb={}
    tb["cmd"]="active.shengdanbaozang"
    tb["params"]={action="refresh"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞宝藏 放弃挖宝",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞宝藏 商店兑换奖励
function socketHelper:activityShengdanbaozangShop(id,callback)
    local tb={}
    tb["cmd"]="active.shengdanbaozang"
    tb["params"]={action="shop",item=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("改装计划抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end




--圣诞狂欢 查看圣诞树养分值
function socketHelper:activityShengdankuanghuanTreePoint(callback)
   local tb={}
    tb["cmd"]="active.shengdankuanghuan"
    tb["params"]={action="treeNum"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞狂欢 查看圣诞树养分值",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞狂欢 领取充值返利奖励
function socketHelper:activityShengdankuanghuanGoldReward(mtype,callback)
   local tb={}
    tb["cmd"]="active.shengdankuanghuan"
    tb["params"]={action="getGoldReward",mType=mtype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞狂欢 领取充值返利奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞狂欢 领取全部充值返利奖励
function socketHelper:activityShengdankuanghuanAllGoldReward(callback)
   local tb={}
    tb["cmd"]="active.shengdankuanghuan"
    tb["params"]={action="wholeReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞狂欢 领取充值返利奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞狂欢 领取圣诞树奖励
function socketHelper:activityShengdankuanghuanTreeReward(mtype,callback)
   local tb={}
    tb["cmd"]="active.shengdankuanghuan"
    tb["params"]={action="getTreeReward",mType=mtype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞狂欢 领取圣诞树奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--远征取出信息
function socketHelper:expeditionGet(callback)
    local tb={}
    tb["cmd"]="expedition.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--远征攻打
function socketHelper:expeditionBattle(fleetinfo,hero,callback,equip,planePos,sequipSkill,at)
    local tb={}
    tb["cmd"]="expedition.battle"
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=planePos,sequipSkill=sequipSkill, at=at}
    troopsTb=GF_reqAddTroops(troopsTb,G_FIGHT_TYPE_YZJ)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征攻打",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--远征领奖
function socketHelper:expeditionReward(id,callback)
    local tb={}
    tb["cmd"]="expedition.reward"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--远征重置
function socketHelper:expeditionReset(callback, t)
    local tb={}
    tb["cmd"]="expedition.reset"
    if t ~= nil then
        tb["params"]={t=t}
    else
        tb["params"]={}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("重置远征军",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--远征商店
function socketHelper:expeditionGetshop(callback)
    local tb={}
    tb["cmd"]="expedition.getshop"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征商店",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--远征战报
function socketHelper:expeditionGetlog(callback)
    local tb={}
    tb["cmd"]="expedition.getlog"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--远征删除战报
function socketHelper:expeditionDelete(id,callback)
    local tb={}
    tb["cmd"]="expedition.delete"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征删除战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--远征商店购买
function socketHelper:expeditionBuy(id,pid,count,callback)
    local tb={}
    tb["cmd"]="expedition.buy"
    tb["params"]={id=id,pid=pid,count=count}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("远征商店购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end


--元旦献礼 1次抽奖/10次抽奖
function socketHelper:activityYuandanxianli( aCtion,nUm,callback )
    local tb = {}
    tb["cmd"]="active.yuandanxianli"
    tb["params"]={action=aCtion,num=nUm}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("元旦献礼，1或10次抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--元旦献礼 7天充值大奖
function socketHelper:activityYuandanxianliBig( aCtion,callback )
    local tb = {}
    tb["cmd"]="active.yuandanxianli"
    tb["params"]={action =aCtion}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("元旦献礼，7天充值最终大奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--元旦献礼 7天每天的领奖信息
function socketHelper:activityYuandanxianliSeven( aCtion,nUm,callback)
    local tb = {}
    tb["cmd"]="active.yuandanxianli"
    tb["params"]={action = aCtion,num = nUm}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("元旦献礼，7天领取每天充值奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--元旦献礼 补签
function socketHelper:activityYuandanxianliSevenBQ( aCtion,nUm,callback)
    local tb = {}
    tb["cmd"]="active.yuandanxianli"
    tb["params"]={action = aCtion,num = nUm}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("元旦献礼，补签",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--配件商店兑换
--param id: 要兑换的商品ID
function socketHelper:accessoryBuy(id,callback,buyNum)
   local tb={}
    tb["cmd"]="accessory.buy"
    tb["params"]={id=id}
    if buyNum then
         tb["params"]["num"]=buyNum
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件商店兑换",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--圣诞狂欢 领取圣诞树奖励
function socketHelper:activityOnlineReward(mtype,callback)
   local tb={}
    tb["cmd"]="active.onlinereward"
    tb["params"]={category=mtype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞狂欢 领取圣诞树奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--坦克嘉年华 抽奖
function socketHelper:activityTankjianianhuaReward(dtype,callback)
    local tb = {}
    tb["cmd"]="active.jianianhua"
    tb["params"]={dtype = dtype}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("坦克嘉年华 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战确定修改上阵人员
function socketHelper:acrossSetteams(members,callback)
    local tb={}
    tb["cmd"]="across.setteams"
    tb["params"]={members=members}
    for k,v in pairs(members) do
        print("k",k,v,type(v))
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("修改上阵人员",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战同步数据
--usegems：军备资金，fleetinfo：部队，hero：英雄，clear：1清除部队和英雄
function socketHelper:acrossSetinfo(usegems,fleetinfo,hero,aName,clear,callback,equip,plane,sequipSkill,at)
    local tb={}
    tb["cmd"]="across.setinfo"
    local troopsTb={usegems=usegems,fleetinfo=fleetinfo,hero=hero,aName=aName,clear=clear,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_JTKFZ)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战同步数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战基地捐献
--method：1 金币，2 资源
function socketHelper:acrossDonate(method,callback)
    local tb={}
    tb["cmd"]="across.donate"
    tb["params"]={method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战基地捐献",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战商店信息和押注信息初始化接口
function socketHelper:acrossBetpointinfo(callback)
    local tb={}
    tb["cmd"]="across.betpointinfo"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战商店和押注初始化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战积分明细接口
function socketHelper:acrossRecord(callback)
    local tb={}
    tb["cmd"]="across.record"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战积分明细",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战购买商品接口 "matchId":"b16","sType":"aShopItems","tId":"a6"}}
--matchId 战斗id
--sType 珍品还是普通
--tId 物品id
function socketHelper:acrossBuy(matchId,sType,tId,callback)
    local tb={}
    tb["cmd"]="across.buy"
    tb["params"]={matchId=matchId,sType=sType,tId=tId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战购买商品",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战获取赛程表
function socketHelper:acrossSchedule(callback)
    local tb={}
    tb["cmd"]="across.schedule"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战获取赛程表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战提取全部资金
function socketHelper:acrossTakegems(callback)
    local tb={}
    tb["cmd"]="across.takegems"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战提取全部资金",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战战报 "category":2,"bid":"b111","round":1,"did":"a","page":1
--"category": 类别 1服内赛， 2跨服赛
--"bid":"b111", 战斗Id
--"round":1, 第几轮
--"did":"a", 第几场
--"page":1  数据的第几页
--noCache:1 及时刷新战报，在战场内用
function socketHelper:acrossReport(category,bid,round,did,page,callback,dtype,noCache)
    local tb={}
    tb["cmd"]="across.report"
    tb["params"]={category=category,bid=bid,round=round,did=did,page=page,dtype=dtype,noCache=noCache}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战击毁坦克统计 "category":2,"bid":"b111","round":1,"did":"a"
--"category": 类别 1服内赛， 2跨服赛
--"bid":"b111", 战斗Id
--"round":1, 第几轮
--"did":"a", 第几场
function socketHelper:acrossTroopsreport(category,bid,round,did,callback)
    local tb={}
    tb["cmd"]="across.troopsreport"
    tb["params"]={category=category,bid=bid,round=round,did=did}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战击毁坦克统计",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战领取献花奖励 "matchId":"b16","detailId":"b16_2_1_a"
-- matchId，本期跨服战id "matchId":"b16"
-- detailId，matchId_服内赛or淘汰赛_第几轮_a or b or c..... "detailId":"b16_2_1_a"
function socketHelper:acrossGetbetreward(matchId,detailId,callback)
    local tb={}
    tb["cmd"]="across.getbetreward"
    tb["params"]={matchId=matchId,detailId=detailId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战领取献花奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战排行榜
function socketHelper:acrossRanking(callback)
    local tb={}
    tb["cmd"]="across.ranking"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战领取排名奖励
function socketHelper:acrossGetrankingreward(callback)
    local tb={}
    tb["cmd"]="across.getrankingreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战领取排名奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战献花
function socketHelper:acrossBet(matchId,detailId,aid,callback)
    local tb={}
    tb["cmd"]="across.bet"
    tb["params"]={matchId=matchId,detailId=detailId,aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团跨服战献花",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团跨服战个人战报详情
function socketHelper:acrossDetailreport(bid,rid,callback)
    local tb={}
    tb["cmd"]="across.detailreport"
    tb["params"]={bid=bid,rid=rid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("个人战报详情",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--许愿炉 金币炉许愿
function socketHelper:activityXuyuanluGoldWish(callback)
    local tb = {}
    tb["cmd"]="active.xuyuanlu"
    tb["params"]={action="gold"}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("许愿炉 金币炉许愿",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--许愿炉 道具炉许愿
function socketHelper:activityXuyuanluPropWish(callback)
    local tb = {}
    tb["cmd"]="active.xuyuanlu"
    tb["params"]={action="resource"}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("许愿炉 道具炉许愿",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--查看关卡详情
function socketHelper:challengeInfo(cid,callback)
    local tb = {}
    tb["cmd"]="challenge.info"
    tb["params"]={cid = cid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("查看关卡详情",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--刷新军功商店信息
function socketHelper:rpShopRefresh(callback)
    local tb = {}
    tb["cmd"]="user.creditshopget"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("刷新军功商店信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军功商店信息购买
function socketHelper:rpShopBuy(id,callback)
    local tb = {}
    tb["cmd"]="user.creditshopbuy"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("军功商店信息购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--配件碎片批量合成
function socketHelper:accessoryBulkCompose(idTb,callback)
    local tb = {}
    tb["cmd"]="accessory.moreupfragment"
    tb["params"]={info=idTb}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("配件碎片批量合成",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--百度云推送初始化之后给后台发个初始化请求
--param bindID: 云推送SDK返回的接口
function socketHelper:pushInit(bindID,callback)
    local tb={}
    tb["cmd"]="user.setpushbind"
    tb["params"]={bind=bindID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("百度云推送初始化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end



--水晶回馈 充值返水晶奖励
function socketHelper:activityShuijinghuikuiReward(gems,callback )
    local tb = {}
    tb["cmd"]="active.shuijinghuikui"
    tb["params"]={action="gemsReward",gems=gems}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("元旦献礼，1或10次抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--水晶回馈 每日首次充值奖励
function socketHelper:activityShuijinghuikuiDailyReward(callback )
    local tb = {}
    tb["cmd"]="active.shuijinghuikui"
    tb["params"]={action="dailyReward"}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("元旦献礼，1或10次抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--新春红包 开启红包
function socketHelper:activityXinchunhongbaoOpenGift(mtype,callback)
   local tb={}
    tb["cmd"]="active.xinchunhongbao"
    tb["params"]={action="getreward",type=mtype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新春红包 开启红包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--新春红包 赠送红包
function socketHelper:activityXinchunhongbaoGiveGift(mtype,uid,callback)
   local tb={}
    tb["cmd"]="active.xinchunhongbao"
    tb["params"]={action="give",type=mtype,giftUid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新春红包 开启红包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--新春红包 记录
function socketHelper:activityXinchunhongbaoReportList(callback)
   local tb={}
    tb["cmd"]="active.xinchunhongbao"
    tb["params"]={action="record"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新春红包 记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
function socketHelper:activityHuoxianmingjiangChoujiang(methodID,callback)
    self:sendReq("active.huoxianmingjiang",{method=methodID},callback)
end

function socketHelper:activityHuoxianmingjiangChoujiangLog(callback)
    self:sendReq("active.huoxianmingjianglog",{},callback)
end

-- playerSkills自动升级
function socketHelper:autoUpdateSkill(tabIdx, callback)
    local tb={}
    tb["cmd"]="skill.checkupgrade"
    tb["params"]={idx=tabIdx}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("技能自动升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 购买建筑自动升级
function socketHelper:autoUpgradeBuildings(callback,useGem)
    local tb={}
    tb["cmd"]="building.buyautoupgrade"
    tb["params"]={useGem=useGem}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买建筑自动升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 建筑自动升级开启
function socketHelper:autoUpgradeBuildingsTurnOn(callback)
    local tb={}
    tb["cmd"]="building.switchautoupgrade"
    tb["params"]={on=1}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("开启建筑自动升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 建筑自动升级关闭
function socketHelper:autoUpgradeBuildingsTurnOff(callback)
    local tb={}
    tb["cmd"]="building.switchautoupgrade"
    tb["params"]={on=0}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("关闭建筑自动升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 建筑自动升级实时刷新
function socketHelper:autoUpgradesyc(bid,buildType,callback)
    local tb={}
    tb["cmd"]="building.upgradeautosync"
    tb["params"]={bid=bid,buildType=buildType}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("刷新建筑自动升级",requestStr)

    if bid==1 or bid=="1" then
        G_sendGerEvent("e1005")
    elseif bid==3 or bid=="3" then
        G_sendGerEvent("e1002")
    elseif btype==1 or btype=="1" then
        G_sendGerEvent("e1009")
    elseif btype==4 or btype=="4" then
        G_sendGerEvent("e1008")
    end
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军资派送活动 抽奖
function socketHelper:activityJunzipaisongLottery(num,callback)
    local tb={}
    tb["cmd"]="active.junzipaisong"
    tb["params"]={dtype=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军资派送活动 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 腾讯活动
function socketHelper:activityGetqqreward(callback)
    local tb={}
    tb["cmd"]="user.getqqreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("腾讯 活动奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--每日答题 当天领奖信息
function socketHelper:dailyAnswerSelfRank(callback)
    local tb = {}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getRankReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日答题 自己中奖记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--每日答题 每题的排名信息
function socketHelper:dailyAnswerRankList(callback)
    local tb = {}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getUserStatus"}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("每日答题 当前每题的排名信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题(获取题目列表)
function socketHelper:dailyAnswerGetTitlelist(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getTitlelist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 题目列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题（选择题目）
function socketHelper:dailyAnswerChoice(questionNum, userChoice, callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="choice",dtype=questionNum,choice=userChoice}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 选择题目",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题（用户的初始状态）
function socketHelper:dailyAnswerGetUserStatus(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getUserStatus"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 用户的初始状态",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--每日答题 排名列表
function socketHelper:dailyAnswerAllRankList(callback)
    local tb = {}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getRanklist",dtype=1}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日答题 所有人中奖记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题 刷新排名和积分
function socketHelper:dailyAnswerGetChoiceStatus(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getChoiceStatus"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 刷新排名和积分",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界Boss获取Boss信息
function socketHelper:BossBattleInfo(callback)
    local tb={}
    tb["cmd"]="boss.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界Boss获取Boss信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--设置世界Boss部队镜像
function socketHelper:BossBattleSettroops(fleetinfo,callback,hero,auto,equip,plane,sequipSkill,at)
    local tb={}
    tb["cmd"]="boss.setinfo"
    local troopsTb={fleetinfo=fleetinfo,hero=hero,auto=auto,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_WBOSS)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("设置世界Boss部队镜像",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界Boss购买buff
function socketHelper:BossBattleBuyBuff(bid,callback)
    local tb={}
    tb["cmd"]="boss.buybuff"
    tb["params"]={bid=bid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("设置世界Boss购买buff",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界Boss伤害排行榜
function socketHelper:BossBattleRank(callback)
    local tb={}
    tb["cmd"]="boss.getrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界Boss伤害排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界Boss领取奖励
function socketHelper:BossBattleGetReward(rank,callback)
    local tb={}
    tb["cmd"]="boss.reward"
    tb["params"]={rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界Boss领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界Boss攻打Boss
function socketHelper:BossBattleAttack(reborn,callback)
    local tb={}
    tb["cmd"]="boss.battle"
    tb["params"]={reborn=reborn}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界Boss攻打Boss",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日答题 当天领奖信息
function socketHelper:dailyAnswerSelfRank(callback)
    local tb = {}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getRankReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日答题 自己中奖记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--每日答题 每题的排名信息
function socketHelper:dailyAnswerRankList(callback)
    local tb = {}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getUserStatus"}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("每日答题 当前每题的排名信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题(获取题目列表)
function socketHelper:dailyAnswerGetTitlelist(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getTitlelist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 题目列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题（选择题目）
function socketHelper:dailyAnswerChoice(questionNum, userChoice, callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="choice",dtype=questionNum,choice=userChoice}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 选择题目",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题（用户的初始状态）
function socketHelper:dailyAnswerGetUserStatus(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getUserStatus"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 用户的初始状态",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--每日答题 排名列表
function socketHelper:dailyAnswerAllRankList(callback)
    local tb = {}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getRanklist",dtype=1}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日答题 所有人中奖记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日答题 刷新排名和积分
function socketHelper:dailyAnswerGetChoiceStatus(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getChoiceStatus"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 刷新排名和积分",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:dailyAnswerGetNowTime(callback)
   local tb={}
    tb["cmd"]="dailyactive.meiridati"
    tb["params"]={action="getnowtime"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(" 每日答题 返回前台同步时间",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 每日领取体力
function socketHelper:activityGetenergy(num,callback)
    local tb={}
    tb["cmd"]="dailyactive.getenergy"
    tb["params"]={dtype=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日领取体力",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--真情有礼
function socketHelper:activeChongZhiYouLi(callback)
    local tb={}
    tb["cmd"]="active.chongzhiyouli"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("真情有礼",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团活跃 获取可领取的资源奖励
function socketHelper:allianceActiveCanReward(callback)
    local tb={}
    tb["cmd"]="alliance.getresource"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界Boss攻打Boss",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--军团活跃 领取资源奖励
function socketHelper:allianceActiveReward(res,callback)
    local tb={}
    tb["cmd"]="alliance.alliancereward"
    tb["params"]={res=res}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团活跃领取资源奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 军事讲坛活动
function socketHelper:activityJunshijiangtanStudy(rType,num,callback)
    local tb={}
    tb["cmd"]="active.junshijiangtan"
    tb["params"]={rType=rType,num=num,action="rand"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事讲坛 学习",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军事讲坛活动
function socketHelper:activityJunshijiangtanGetReward(callback)
    local tb={}
    tb["cmd"]="active.junshijiangtan"
    tb["params"]={action="rankReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事讲坛 领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军事讲坛活动
function socketHelper:activityJunshijiangtanGetanklist(callback)
    local tb={}
    tb["cmd"]="active.junshijiangtan"
    tb["params"]={action="ranklist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军事讲坛 排名列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end



--军团改名
function socketHelper:changeAllianceName(uid,name,callback,usep)
    local tb={}
    tb["cmd"]="alliance.setname"
    tb["params"]={uid=uid,name=name,usep=usep}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团改名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星科技获取数据
--返回 "data": {"alien": {"used": {},"info": {}}},
-- used  是装备在坦克上的科技
-- info  是解锁的科技和科技等级
function socketHelper:alienGet(callback)
    local tb={}
    tb["cmd"]="alien.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星科技数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--异星科技升级科技  id  是科技的id
function socketHelper:alienUpgrade(id,callback)
    local tb={}
    tb["cmd"]="alien.upgrade"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星科技升级科技",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--异星科技使用科技到坦克上
-- id  是科技的id:t1
-- ttype  是坦克的id:a10001
-- p 是要装配的位置:1
function socketHelper:alienUse(id,ttype,p,callback)
    local tb={}
    tb["cmd"]="alien.use"
    tb["params"]={id=id,ttype=ttype,p=p}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星科技使用科技",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--异星科技解锁科技，卡槽位置
-- ttype  是坦克的id:a10001
-- solt 解锁第几个位置
function socketHelper:alienOpensolt(ttype,solt,callback)
    local tb={}
    tb["cmd"]="alien.opensolt"
    tb["params"]={ttype=ttype,solt=solt}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星科技解锁科技",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--异星科技改装坦克
--id 科技id
--count 数量
function socketHelper:alienAddtroops(id,count,tid,callback)
    local tb={}
    tb["cmd"]="alien.addtroops"
    tb["params"]={id=id,count=count,tid=tid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星科技改装坦克",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--异星科技礼物操作
--param action: 初始化还是送礼还是接受
--param uidTb: 收取和赠送时候的参数uid
function socketHelper:alienGift(action,uidTb,callback)
    local tb={}
    tb["cmd"]="alien.gift"
    tb["params"]={action=action}
    if(uidTb)then
        tb["params"]["uids"]=uidTb
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星科技初始化礼物",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--连续充值送将领 补签
function socketHelper:activitySendGeneralSevenBQ( aCtion,nUm,callback)
    local tb = {}
    tb["cmd"]="active.songjiangling"
    tb["params"]={action = aCtion,num = nUm}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("连续充值送将领，补签",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--连续充值送将领 领取最终大奖
function socketHelper:activitySendGeneralLastReward( aCtion,callback)
    local tb = {}
    tb["cmd"]="active.songjiangling"
    tb["params"]={action = aCtion}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("连续充值送将领，领取最终大奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--名将
function socketHelper:activeMingjiangchoujiang(num,callback)
    local tb={}
    tb["cmd"]="active.huoxianmingjianggai"
    tb["params"]={action="rand",method=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--名将
function socketHelper:activeMingjiangLog(callback)
    local tb={}
    tb["cmd"]="active.huoxianmingjianggailog"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将 抽奖记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--名将
function socketHelper:activeMingjiangRank(callback)
    local tb={}
    tb["cmd"]="active.huoxianmingjianggai"
    tb["params"]={action="ranklist"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将 排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--名将
function socketHelper:activityMingjiangGetReward(callback)
    local tb={}
    tb["cmd"]="active.huoxianmingjianggai"
    tb["params"]={action="rankReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将 领取排名奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--名将
function socketHelper:activityMingjianggetScoreReward(callback)
    local tb={}
    tb["cmd"]="active.huoxianmingjianggai"
    tb["params"]={action="getScoreReward"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将 领取荣誉点奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end
-- vip特权礼包
function socketHelper:vipgiftreward(callback)
    local tb={}
    tb["cmd"]="user.vipgiftreward"
    tb["params"]={group="a",config=1}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("vip特权礼包 奖励列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- vip特权礼包
function socketHelper:vipgiftLingquOrGoumai(num,callback)
    local tb={}
    tb["cmd"]="user.vipgiftreward"
    tb["params"]={group="a",num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("vip特权礼包 领取or购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])

end

--精炼
function socketHelper:accessoryPurifying(count,method,key,tank,value,callback)
    local tb={}
    tb["cmd"]="accessory.succinct"
    tb["params"]={count=count,method=method,p=key,tank=tank,value=value}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件 精炼",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--精炼 保存
function socketHelper:accessoryPurifyingSave(use,callback)
    local tb={}
    tb["cmd"]="accessory.usesuccinct"
    tb["params"]={use=use}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("精炼 保存",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--幸运转盘
function socketHelper:mayDay(method,rate,callback)
    local tb = {}
    tb["cmd"]="active.xingyunzhuanpan"
    tb["params"]={method=method,rate=rate}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("幸运转盘 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--幸运转盘购买
function socketHelper:mayDayBuy(id,callback)
    local tb = {}
    tb["cmd"]="active.xingyunzhuanpanbuy"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("幸运转盘 商店购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--钛矿丰收周
-- day 是领取每天充值金币对应给的资源 就是pf中的key
-- l   是每天登录的奖励
-- t   是生产坦克的奖励
-- r  =1 =2 是领取两档的奖励 
function socketHelper:TitaniumOfharvestGetReward(day,l,t,r,callback)
    local tb={}
    tb["cmd"]="active.taibumperweek"
    tb["params"]={day=day,l=l,t=t,r=r}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("钛矿丰收周 领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--战斗之路领奖
function socketHelper:getBattleRoadReward(id,callback)
    local tb={}
    tb["cmd"]="active.battleRoadreward"
    tb["params"]={action=1,index=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("战斗之路领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--七夕舰桥相会领奖
function socketHelper:getQiXiReward(index,callback)
    local tb={}
    tb["cmd"]="active.qixi"
    tb["params"]={index=index}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("七夕舰桥相会领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 繁荣度刷新与购买
function socketHelper:getOrBuyBoom(action,index,callback)
    local tb={}
    tb["cmd"]="boom.get"
    tb["params"]={action=action,index=index}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获得繁荣度",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 附近信息探索
function socketHelper:getNearInfo(callback)
    local tb={}
    tb["cmd"]="map.lookuptarget"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("附近探索",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
function socketHelper:upgradeDaily(type,callback)
    local tb={}
    tb["cmd"]="user.dailylotterycfg"
    tb["params"]={type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("幸运抽奖奖励升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:userSignUpgrade(callback)
    local tb={}
    tb["cmd"]="user.signawardcfg"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("签到奖励升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 月度将领 领奖
function socketHelper:acYueduHeroLingjiang(action,callback)
    local tb = {}
    tb["cmd"]="active.yuedujiangling"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("月度将领 领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--更改人物头像
function socketHelper:changePlayerPhoto(pic,callback,bid,aid,eid,cid)
    local tb = {}
    tb["cmd"]="user.setpic"
    tb["params"]={pic=pic}
    if bid then--bid:头像框
        tb["params"].bid = bid
    end
    if aid then--aid:挂件
        tb["params"].aid = aid
    end
    if eid then--eid:聊天气泡
        tb["params"].eid = eid
    end
    if cid then--cid:名片
        tb["params"].cid = cid
    end
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("更改人物头像",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:pickUpFloater(callback)
    local tb = {}
    tb["cmd"]="user.floater"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("拾取漂浮物",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 卡夫卡的馈赠 -- action 1 选择奖励，2 领取奖励  -- cid 金币档位序号，mid 奖励序号
function socketHelper:acKafkaGift(action,cid,mid,callback)
    local tb = {}
    tb["cmd"]="active.kafkagift"
    tb["params"]={action=action,cid=cid,mid=mid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("卡夫卡的馈赠",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 输入验证码领取奖励接口
function socketHelper:checkcodereward(callback)
    local tb = {}
    tb["cmd"]="user.checkcodereward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("输入验证码领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:finishRealNameRegister(callback,age)
    local tb = {}
    tb["cmd"]="user.auth"
    tb["params"]={age=age}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("完成实名认证",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--关卡扫荡 num 扫荡次数   repair 修复方式（nil, glodCost, gemCost）
function socketHelper:challageRaid(data,callback)
    local tb={}
    tb["cmd"]="challenge.raid"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("关卡扫荡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--充值大回馈
function socketHelper:rechargefeedback(callback)
    local tb={}
    tb["cmd"]="active.rechargefeedback"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--充值礼包活动的接口，（领取奖励和获取排行榜）
function socketHelper:rechargebagRequest(action,method,rank,callback)
    local tb={}
    tb["cmd"]="active.rechargebag"
    tb["params"]={action=action,method=method,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("充值礼包活动的接口",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--奔赴前线活动领取积分奖励接口
function socketHelper:receiveIntegralRewards(rewardId,callback)
    local tb={}
    tb["cmd"]="active.benfuqianxian"
    tb["params"]={rewardId=rewardId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("奔赴前线活动领取积分奖励接口",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 配件嘉年华
function socketHelper:acPjjnh(action,free,num,aname,method,callback)
    local tb={}
    tb["cmd"]="active.pjjnh"
    tb["params"]={action=action,free=free,num=num,aname=aname,method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件嘉年华",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--将领授勋: 接受授勋任务
--param hid: 要开始授勋任务的将领id
function socketHelper:heroHonorAccept(hid,callback)
    local tb = {}
    tb["cmd"]="hero.acceptfeat"
    tb["params"]={hid=hid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("接受授勋任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--将领授勋：执行授勋
--param hid: 要授勋的英雄ID
function socketHelper:heroHonorWakeUp(hid,callback)
    local tb = {}
    tb["cmd"]="hero.feathero"
    tb["params"]={hid=hid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("执行授勋",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--将领授勋：放弃授勋任务
--param hid: 要授勋的英雄ID
function socketHelper:heroHonorCancel(hid,callback)
    local tb = {}
    tb["cmd"]="hero.canceltask"
    tb["params"]={hid=hid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("放弃授勋任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--将领授勋：领悟
--param hid: 领悟的将领ID
--param type: 用金币还是勋章
--param position: 领悟的是第几个位置的授勋技能
function socketHelper:heroApperception(hid,type,position,callback)
    local tb = {}
    tb["cmd"]="hero.apperception"
    tb["params"]={hid=hid,type=type}
    if(position)then
        tb["params"]["ption"]=position
    end
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("将领领悟",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--将领授勋：替换领悟技能
--param hid: 领悟的将领ID
--param sid: 选中替换的技能ID
--param position: 替换的是第几个位置的授勋技能，从1开始
function socketHelper:heroUseskill(hid,sid,position,callback)
    local tb = {}
    tb["cmd"]="hero.useskill"
    tb["params"]={hid=hid,sid=sid}
    if(position)then
        tb["params"]["ption"]=position
    end
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("替换领悟技能",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 将领礼包（两将领） 抽奖  method =1  免费   2  是一次    3 是10次  action =rand  抽奖  ranklist  排行榜 rankreward  领取排行榜奖励  ? 是当前你自己的排行
function socketHelper:acHeroGiftSending(aCtion,method,callback,rank)
    local tb = {}
    tb["cmd"]="active.twohero"
    tb["params"]={action=aCtion,method=method,rank=rank}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("两将领 抽奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 电磁坦克 组装
function socketHelper:acDiancitankeZuzhuang(num,aid,callback)
    self:sendReq("active.diancitanke", {action=2,aid=aid,num=num}, callback)
end
--"action":1,"aname":"olympic","awardNum":"awardNum"
function socketHelper:acOlympicSoc(action,aname,callback)
    local tb={}
    tb["cmd"]="active.olympic"
    tb["params"]={action=action,aname=aname}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("奥运五环",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 电磁坦克 抽奖
function socketHelper:acDiancitankeChoujiang(mul,tid,free,callback)
    self:sendReq("active.diancitanke", {action=1,tid=tid,mul=mul,free=free}, callback)
end

-- 超级装备折扣0点刷新
function socketHelper:acSuperEquipOffRefresh(callback)
    local tb = {}
    tb["cmd"]="active.superEquipOff"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("超级装备折扣0点刷新",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 超级装备进阶
function socketHelper:acSuperEquip(idx,callback)
    local tb = {}
    tb["cmd"]="active.superEquipEvent"
    tb["params"]={index=idx}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--名将培养活动抽奖以及获取抽奖记录的接口
function socketHelper:trainHeroLottery(trainType,isFree,callback)
    local tb={}
    tb["cmd"]="active.mingjiangpeiyang"
    tb["params"]={action=trainType,free=isFree}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将培养活动抽奖以及获取抽奖记录的接口",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--中秋赏月活动刷新任务，领取任务奖励接口
function socketHelper:midAutumnRequest(action,cost,key,num,rank,callback)
    local tb={}
    tb["cmd"]="active.midautumn"
    tb["params"]={action=action,cost=cost,t=key,num=num,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("中秋赏月活动刷新任务，领取任务奖励接口",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--国庆活动 action 0.获取活动数据【可用于凌晨刷新】 1.刷新转盘 2.转盘抽奖 3.道具兑换 4.领取任务奖励
--num (抽取次数1 or 10)
--目标id(兑换时是兑换道具的id，任务时是任务id)
function socketHelper:nationDayRequest(action,num,id,callback)
    local tb={}
    tb["cmd"]="active.nationalday"
    tb["params"]={action=action,num=num,id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("国庆活动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- @params action 0.获取活动数据【可用于凌晨刷新】 1.兑换集字奖励 2.领取戎马生涯奖励 3.领取充值奖励
-- @params id 目标id(兑换时是兑换目标的id)
function socketHelper:anniversaryReq(action,id,callback)
    local tb={}
    tb["cmd"]="active.anniversary"
    tb["params"]={action=action,id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--不给糖就捣蛋
function socketHelper:halloweenReward(action,callback,pid,ptype)
    local tb={}
    tb["cmd"]="active.halloween"
    tb["params"]={action=action,pid=pid,ptype=ptype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("不给糖就捣蛋",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--双十一
function socketHelper:double11PanicBuying( callback,action,shop,sid,shophour,nexthang )
    local tb={}
    tb["cmd"] ="active.doubleeleven"
    tb["params"] ={action=action,shop=shop,sid =sid,shophour = shophour,nexthang=nexthang}
    self:addBaseInfo(tb)
    local  requestStr = G_Json.encode(tb)
    print("双十一 抢购",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--闪购市场
function socketHelper:sgshopPanicBuying( callback,action,shop,sid,shophour,nexthang,buy,item,id)
    local tb={}
    tb["cmd"] ="active.sgshop"
    tb["params"] ={action=action,shop=shop,sid =sid,shophour = shophour,nexthang=nexthang, buy=buy,item=item,id=id}
    self:addBaseInfo(tb)
    local  requestStr = G_Json.encode(tb)
    print("双十一 抢购",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--团购市场
function socketHelper:double112018PanicBuying( callback,action,shop,sid,shophour,nexthang,buy,item,id)
    local tb={}
    tb["cmd"] ="active.double112018"
    tb["params"] ={action=action,shop=shop,sid =sid,shophour = shophour,nexthang=nexthang, buy=buy,item=item,id=id}
    self:addBaseInfo(tb)
    local  requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 圣诞节大作战活动数据
-- action = "get" 是获取恶魔状态，初始化
-- action = "rand"   抽奖   额外参数 method =1 是免费的  =2 是一次  =3 是十连抽
-- action = "rank"   排行榜   额外参数  method=1 是活跃   =2 是贡献榜
-- action = "rankreward"  排行榜奖励   额外参数 mthod=1 是活跃奖励  =2 是贡献奖励   rank =1 是前端传的排名  
-- action = "devote"  贡献到达一定值的奖励   额外参数  method =1  某档
function socketHelper:activeChristmasfight(action,method,callback,rank)
    local tb={}
    tb["cmd"]="active.christmasfight"
    tb["params"]={action=action,method=method,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("圣诞节大作战",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- active.limitsequip
-- 限时装备活动
-- @params action 0.获取活动数据【可用于凌晨刷新】 1.装备抽奖 2.领取终极奖励 3.商店兑换
-- @params num (抽取次数1 or 10)
-- @params id 目标id(兑换时是兑换目标的id)
function socketHelper:limitsequip(action,num,id,callback)
    local tb={}
    tb["cmd"]="active.limitsequip"
    tb["params"]={action=action,num=num,id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 活动 圣诞前夕
function socketHelper:chrisEveSend(callback,action,method,sid,tuid,rank,user)
    local tb = {}
    tb["cmd"]="active.shengdanqianxi"
    tb["params"]={action=action,method=method,sid=sid,tuid=tuid,rank=rank,user=user}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("活动 圣诞前夕",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 开年大吉 元旦
function socketHelper:activityOpenyear(action,callback,tid,count,cid)
    local tb={}
    tb["cmd"]="active.openyear2024"
    tb["params"]={action=action,tid=tid,cid = cid,count=count}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("开年大吉",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:sendReq(cmd, params, callback,waitingFlag)
    local tb={cmd=cmd, params=params}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print(requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],waitingFlag)
end
