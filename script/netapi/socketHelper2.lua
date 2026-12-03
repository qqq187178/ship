socketHelper2={
    requestID=0,
    requestArr={},
    isSending=false,
    isConnected=false
}

--取消所有队列
function socketHelper2:cancleAllWaitQueue()
    for k,v in pairs(self.requestArr) do
        v=nil
    end
    self.requestArr=nil
    self.requestArr={}
    self.isSending=false
end

function socketHelper2:dispose()
    self.requestID=0
    for k,v in pairs(self.requestArr) do
        v=nil
    end
    self.requestArr={}
    self.isSending=false
    if SocketHandler2~=nil then
        SocketHandler2:shared():disConnect()
    end
end

function socketHelper2:receivedResponse(cmd,rnum)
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
function socketHelper2:socketConnect(host,port,connectHandler)
    local function netHandler(...)
         base:netHandler2(...)
    end
    local function onConnect( ... )
        self.isConnected=true
        base:cancleNetWait()
        base:cancleWait()
        if(connectHandler)then
            connectHandler()
        end
    end
    base:setWait()
    if SocketHandler2~=nil then
        SocketHandler2:shared():registerCheckNetHandler(netHandler)
        SocketHandler2:shared():connectServer(host,port,onConnect) --连接服务器
    end
    
end

--添加数据请求队列
function socketHelper2:sendRequest(str,callback,cmd,isShowLoadingWhenNetErr)
    if isShowLoadingWhenNetErr==nil then
        isShowLoadingWhenNetErr=true
    end
    if isShowLoadingWhenNetErr==true then
        base:setWait()
    end
    local has=false
    for k,v in pairs(self.requestArr) do
        print("已经存在了吗？",cmd,v[3])
        if v~=nil and v[3]==cmd then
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
        self.isSending=true
        self:realSendRequest()
    end
end
--真正发送请求
function socketHelper2:realSendRequest()
    if self.requestArr[1]~=nil then
        
        self.requestArr[1]["sendTime"]=G_getCurDeviceMillTime()
        local requestTb=G_Json.decode(tostring(self.requestArr[1][1]))
        requestTb["logints"]=base.logints
        requestTb["access_token"]=base.access_token
        local newStr=G_Json.encode(requestTb)
        if SocketHandler2~=nil then
            SocketHandler2:shared():sendRequest(newStr,self.requestArr[1][2],self.requestArr[1][3],self.requestArr[1][4])
        end
    end
end

function  socketHelper2:tick()
    if SocketHandler2~=nil then
        SocketHandler2:shared():getData()
    end
    
end

function socketHelper2:slowTick()
    if self.requestArr~=nil and self.requestArr[1]~=nil then
         if tonumber(self.requestArr[1]["sendTime"])~=nil then 
                if  (G_getCurDeviceMillTime()-tonumber(self.requestArr[1]["sendTime"]))>=12000 then
                     self:cancleAllWaitQueue()
                end
         end
    end
end


--添加公共参数
function socketHelper2:addBaseInfo(tb)
    self.requestID=self.requestID+1
    print("用户ID:==",playerVoApi:getUid())
    tb["uid"]=(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid())
    tb["ts"]=base.serverTime
    tb["rnum"]=self.requestID
    tb["zoneid"]=base.curZoneID
    if newGuidMgr:isNewGuiding()==true and tb["cmd"]~="user.sync" then
        tb["tutorial"]=newGuidMgr:getTaskID(tb["cmd"])
    elseif playerVoApi:getTutorial()==9 and newGuidMgr:isNewGuiding()==false and tb["cmd"]=="user.sync" then
        tb["tutorial"]=10
    end
    tb["access_token"]=base.access_token
    tb["logints"]=base.logints
    tb["version"]=G_Version
    tb["client_ip"]=base.client_ip
    tb["pname"]=base.platusername
    tb["platid"]=(base.platformUserId==nil and G_getTankUserName() or base.platformUserId)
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
    tb["kuangchan"]=G_getChatEncrypt(base.serverTime,tb["uid"],base.curZoneID)
end

function socketHelper2:disConnect()
    self.isConnected=false
end

--跨服军团战初始化战场数据
function socketHelper2:serverWarTeamFightInit(bid,aid,roundID,battleID,callback,isShowLoading)
    local tb={}
    tb["cmd"]="acrossserver.get"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战初始化战场数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--跨服军团战玩家移动
function socketHelper2:serverWarTeamMove(bid,aid,roundID,battleID,targetID,callback,isShowLoading)
    local tb={}
    tb["cmd"]="acrossserver.move"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID,target=targetID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战移动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--跨服军团战购买buff
function socketHelper2:serverWarTeamBuyBuff(bid,aid,roundID,battleID,buffID,callback,isShowLoading)
    local tb={}
    tb["cmd"]="acrossserver.buybuff"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID,buff=buffID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战购买buff",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--跨服军团战加速
function socketHelper2:serverWarTeamAccelerate(bid,aid,roundID,battleID,callback,isShowLoading)
    local tb={}
    tb["cmd"]="acrossserver.speedup"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战加速",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--跨服军团战复活
function socketHelper2:serverWarTeamRevive(bid,aid,roundID,battleID,callback,isShowLoading)
    local tb={}
    tb["cmd"]="acrossserver.revive"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战复活",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--跨服军团战刷新比分
function socketHelper2:serverWarTeamGetPoints(bid,aid,roundID,battleID,callback,isShowLoading)
    local tb={}
    tb["cmd"]="acrossserver.getpoint"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战刷新比分",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--跨服军团战发送指令
function socketHelper2:serverWarTeamOrder(bid,aid,roundID,battleID,order,callback)
    local tb={}
    tb["cmd"]="acrossserver.sendcommand"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID,command=order}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战发送指令",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--跨服军团战获取当前部队信息
function socketHelper2:acrossserverGetactiontroops(bid,aid,roundID,battleID,callback)
    local tb={}
    tb["cmd"]="acrossserver.getactiontroops"
    tb["params"]={bid=bid,aid=aid,round=roundID,group=battleID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服军团战当前部队信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

----------------------以下是群雄争霸----------------------
--群雄争霸报名
function socketHelper:areateamwarApply(aid,callback)
    local tb={}
    tb["cmd"]="areateamwar.apply"
    tb["params"]={aid=aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸报名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 先写到 这 之后确认  秦艳兵
-- 报名军团信息 报名清单
function socketHelper:getRegistrationlist(callback)
    local tb={}
    tb["cmd"]="areateamwar.applyrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸 报名军团清单",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 群雄争霸初始化
function socketHelper:areateamwarCrossinit(callback,ref)
    local tb={}
    tb["cmd"]="areateamwar.crossinit"
    tb["params"]={ref=ref}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸初始化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 群雄争霸设置部队
-- params:clear=1 清除所有部队
-- params:usegems=1000 设置带入的军饷参数
-- params:line,fleetinfo,hero 设置部队的参数
-- params:emblemID 军徽
function socketHelper:areateamwarSetinfo(usegems,line,fleetinfo,hero,callback,clear,group,emblemID,plane,sequipSkill,at)
    print("emblemID",emblemID)
    local tb={}
    tb["cmd"]="areateamwar.setinfo"
    local troosTb={usegems=usegems,line=line,fleetinfo=fleetinfo,hero=hero,clear=clear,group=group,equip=emblemID,plane=plane,sequipSkill=sequipSkill,at=at}
    troosTb=GF_reqAddTroops(troosTb,G_FIGHT_TYPE_QXZB1)
    tb["params"]=troosTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸设置部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 群雄争霸商店购买物品
function socketHelper:areateamwarBuy(tId,callback)
    local tb={}
    tb["cmd"]="areateamwar.buy"
    tb["params"]={tId=tId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸商店购买物品",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 群雄争霸获取报名信息
function socketHelper:areateamwarGetapply(callback)
    local tb={}
    tb["cmd"]="areateamwar.getapply"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸获取报名信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 群雄争霸提取军饷
function socketHelper:areateamwarTakegems(gems,callback)
    local tb={}
    tb["cmd"]="areateamwar.takegems"
    tb["params"]={gems=gems}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸提取军饷",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 群雄争霸获取积分明细
function socketHelper:areateamwarPointlog(callback)
    local tb={}
    tb["cmd"]="areateamwar.pointlog"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸获取积分明细",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--群雄争霸初始化战场
--param aid: 军团的id
--param bid: 本次群雄争霸赛的id
--param group: 所在军团的分组
function socketHelper2:serverWarLocalInit(aid,bid,group,callback,isShowLoading)
    local tb={}
    tb["cmd"]="areateamwarserver.get"
    tb["params"]={aid=aid,bid=bid,group=group}
    if(isShowLoading)then
        tb["params"]["init"]=true
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸初始化战场",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isShowLoading)
end

--群雄争霸移动
--param aid: 军团的id
--param bid: 本次群雄争霸赛的id
--param group: 所在军团的分组
--param target: 目标城市
--param troop: 部队编号, 1,2,3
function socketHelper2:serverWarLocalMove(aid,bid,group,target,troop,callback)
    local tb={}
    tb["cmd"]="areateamwarserver.move"
    tb["params"]={aid=aid,bid=bid,group=group,target=target,sn=troop}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸移动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--群雄争霸买活
--param aid: 军团的id
--param bid: 本次群雄争霸赛的id
--param group: 所在军团的分组
--param troop: 部队编号, 1,2,3
function socketHelper2:serverWarLocalRevive(aid,bid,group,troop,callback)
    local tb={}
    tb["cmd"]="areateamwarserver.revive"
    tb["params"]={aid=aid,bid=bid,group=group,sn=troop}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸买活",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--群雄争霸发送指令
--param aid: 军团的id
--param bid: 本次群雄争霸赛的id
--param group: 所在军团的分组
--param target: 要发命令的城市ID
--param type: 发的是哪个指令
function socketHelper2:serverWarLocalOrder(aid,bid,group,order,callback)
    local tb={}
    tb["cmd"]="areateamwarserver.sendcommand"
    tb["params"]={aid=aid,bid=bid,group=group,command=order}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸发送指令",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--群雄争霸买buff
--param aid: 军团的id
--param bid: 本次群雄争霸赛的id
--param group: 所在军团的分组
--param buffID: 要买的buffID
function socketHelper2:serverWarLocalBuyBuff(aid,bid,group,buffID,callback)
    local tb={}
    tb["cmd"]="areateamwarserver.buybuff"
    tb["params"]={aid=aid,bid=bid,group=group,buff=buffID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸买buff",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--群雄争霸刷新部队信息
--param aid: 军团的id
--param bid: 本次群雄争霸赛的id
--param group: 所在军团的分组
function socketHelper2:serverWarLocalTroop(aid,bid,group,callback)
    local tb={}
    tb["cmd"]="areateamwarserver.getactiontroops"
    tb["params"]={aid=aid,bid=bid,group=group}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("群雄争霸刷新部队信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
----------------------以上是群雄争霸----------------------

function socketHelper2:crazykarenaGetUserinfo(roomid, targetuid, callback,st)
    local tb = {}
    tb["cmd"] = "activeserver.arena.crazytankinfo"
    tb["params"] = {index = roomid, uid = targetuid,st = st}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("疯狂小队巅峰竞技场玩家信息同步",requestStr)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 联合利剑竞技场玩家信息同步 type(targetuid) == table
function socketHelper2:lhljkarenaGetUserinfo(roomid, targetuid, st, callback)
    local tb = {}
    tb["cmd"] = "activeserver.lhljarena.lhljBoxinfo"
    tb["params"] = {index = roomid, uids = targetuid, st=st}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 世界杯活动 押注
function socketHelper:acSjbjc_bet(method,money,group,ball,rate,country,callback)
    self:sendReq("active.qsjc.bet",{method=method,money=money,group=group,ball=ball,rate=rate,country=country},callback)
end

-- 世界杯活动 领取竞猜奖励
function socketHelper:acSjbjc_betreward(method,cid, callback)
    self:sendReq("active.qsjc.betreward",{method=method, cid=cid},callback)
end

-- 世界杯活动 竞猜一键领奖tab1
function socketHelper:acQsjc_receive(callback, isAll, day, group)
    if day then
        day = tonumber(day) or tonumber(RemoveFirstChar(day))
    end
    self:sendReq("active.qsjc.receive",{isall=isAll,day=day,group=group},callback)
end

-- 世界杯活动 竞猜排行榜
function socketHelper:acQsjc_getrank(callback)
    self:sendReq("active.qsjc.getrank",{},callback)
end

-- 贸易战 获取掠夺列表
function socketHelper2:tradeWar_getRobList(callback,level,aid)
    local tb = {}
    tb["cmd"] = "tradewarserver.getroblist"
    tb["params"] = {level=level,aid=aid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 获取掠夺目标信息（个人护航目标）
function socketHelper2:tradeWar_getPersonTradeInfo(callback,rob)
    local tb = {}
    tb["cmd"] = "tradewarserver.robinfo"
    tb["params"] = {rob=rob}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 获取掠夺目标信息（军团护航目标）
function socketHelper2:tradeWar_getAllianceTradeInfo(callback,rob)
    local tb = {}
    tb["cmd"] = "tradewarserver.gettraininfo"
    tb["params"] = {rob=rob}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 获取地图数据（已弃用）
function socketHelper2:tradeWar_getMapData(callback,x1,x2,y1,y2)
    local tb = {}
    tb["cmd"] = "tradewarserver.getmap"
    tb["params"] = {x1=x1,x2=x2,y1=y1,y2=y2}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 战斗（个人护航 or npc）
function socketHelper2:tradeWar_pBattle(callback,targetid)
    local tb = {}
    tb["cmd"] = "tradewarserver.traderob"
    tb["params"] = {targetid=targetid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 战斗（军团护航）
function socketHelper2:tradeWar_aBattle(callback,targetid)
    local tb = {}
    tb["cmd"] = "tradewarserver.trainbattle"
    tb["params"] = {targetid=targetid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 获取地图数据（返回玩家数据，航线前端随机生成虚拟的）
function socketHelper2:tradeWar_getMapDataNew(callback,rob,flag,user,skinType)
    local tb = {}
    tb["cmd"] = "tradewarserver.getruinfo"
    tb["params"] = {rob=rob,flag=flag,user=user,skinType=skinType}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 护航日志
function socketHelper2:tradeWar_tradeLog(callback,rob)
    local tb = {}
    tb["cmd"] = "tradewarserver.getlogs"
    tb["params"] = {rob=rob}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 贸易战 查看部队信息
function socketHelper2:tradeWar_pTroopInfo(callback,rob)
    local tb = {}
    tb["cmd"] = "tradewarserver.robtroops"
    tb["params"] = {rob=rob}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争 查看赛程 bType：1=小组赛 2=淘汰赛
function socketHelper2:kingBattle_teamSchedule(callback,bType,bid,session,et)
    local tb = {}
    tb["cmd"] = bType == 1 and "kingbattleserver.teamschedule" or "kingbattleserver.kingschedule"
    tb["params"] = {bid=bid,session=session,et=et}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争 军团排行信息
function socketHelper2:kingBattle_ranklist(callback,bid,battleType,session,platid,aid,matchinfo)
    local tb = {}
    tb["cmd"] = "kingbattleserver.ranklist"
    tb["params"] = {bid=bid,battleType=battleType,session=session,platid=platid,aid=aid,matchinfo=matchinfo}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争 地图线路详情数据
function socketHelper2:kingBattle_getmapview(callback,bid,platid,aid,build,line,matchinfo,d)
    local tb = {}
    tb["cmd"] = "kingbattleserver.getmapview"
    tb["params"] = {bid=bid,platid=platid,aid=aid,build=build,line=line,matchinfo=matchinfo,d=d}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争 每日积分胜负
function socketHelper2:kingBattle_getrelist(callback,bid,platid,aid)
    local tb = {}
    tb["cmd"] = "kingbattleserver.getrelist"
    tb["params"] = {bid=bid,platid=platid,aid=aid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争 查看指定建筑成员信息
function socketHelper2:kingBattle_getuinfo(callback,bid,platid,uid)
    local tb = {}
    tb["cmd"] = "kingbattleserver.getuinfo"
    tb["params"] = {bid=bid,platid=platid,uid=uid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争 攻击建筑
function socketHelper2:kingBattle_attack(callback,bid,platid,aid,buildid,matchinfo)
    local tb = {}
    tb["cmd"] = "kingbattleserver.attack"
    tb["params"] = {bid=bid,platid=platid,aid=aid,buildid=buildid,matchinfo=matchinfo}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 初始化
function socketHelper2:trioWar_init(callback,bid,platid,stage)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.getuser"
    tb["params"] = {bid=bid,platid=platid,stage=stage}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 创建队伍
function socketHelper2:trioWar_createTeam(callback,bid,platid,stage)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.creatteam"
    tb["params"] = {bid=bid,platid=platid,stage=stage}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 队伍列表or队伍信息
-- teamId：有teamId，则获取队伍信息数据，无teamId，返回队伍列表
function socketHelper2:trioWar_teamInfo(callback,bid,platid,stage,teamid,flag)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.getteamlist"
    tb["params"] = {bid=bid,platid=platid,stage=stage,teamid=teamid,flag=flag}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 加入队伍
function socketHelper2:trioWar_teamJoin(callback,bid,platid,stage,teamid)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.jointeam"
    tb["params"] = {bid=bid,platid=platid,stage=stage,teamid=teamid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 退出队伍
function socketHelper2:trioWar_teamExit(callback,bid,platid,stage)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.quitteam"
    tb["params"] = {bid=bid,platid=platid,stage=stage}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 队长踢人
function socketHelper2:trioWar_teamRemove(callback,bid,platid,stage,muid)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.fquitteam"
    tb["params"] = {bid=bid,platid=platid,stage=stage,muid=muid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 改变出站顺序
function socketHelper2:trioWar_teamChangeIdx(callback,bid,platid,stage,seq)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.changepos"
    tb["params"] = {bid=bid,platid=platid,stage=stage,seq=seq}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 刷新挑战列表
function socketHelper2:trioWar_battleList(callback,bid,platid,stage)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.ratkinfo"
    tb["params"] = {bid=bid,platid=platid,stage=stage}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 战斗
function socketHelper2:trioWar_teamBattle(callback,bid,platid,stage,teamidx)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.attack"
    tb["params"] = {bid=bid,platid=platid,stage=stage,teamidx=teamidx}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 排行榜
function socketHelper2:trioWar_rankList(callback,bid,platid,stage)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.getrank"
    tb["params"] = {bid=bid,platid=platid,stage=stage}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 王者之争3v3 荣誉对决 战斗记录
function socketHelper2:trioWar_recordList(callback,bid,platid,stage,teamid)
    local tb = {}
    tb["cmd"] = "triowarserver.optcross.getrlist"
    tb["params"] = {bid=bid,platid=platid,stage=stage,teamid=teamid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 推送问题，写死zoid
function socketHelper2:addBaseInfo_hhzf(tb)
    local vo = acHhzfVoApi:getVo()
    tb["zoneid"]=1
end

-- 幻海争锋 请求地图数据
function socketHelper2:seawarserver_getmap(callback,rect)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.getmap"
    tb["params"] = rect
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 跨服获取玩家数据
function socketHelper2:seawarserver_userinfo(callback)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.userinfo"
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 军装信息
function socketHelper2:seawarserver_getaum(callback,tuid)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.getaum"
    tb["params"] = {tuid=tuid}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 跨服出征攻打
function socketHelper2:seawarserver_attack(callback,params)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.attack"
    tb["params"] = params
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 如果当前时间大于返回时间，主动调下后端返回
-- cronid 队列id
-- target 地点
-- attacker 进攻方
function socketHelper2:seawarserver_attackBack(callback,cronid,target,attacker)
    local tb = {}
    tb["cmd"] = "seawarserver.attack"
    tb["params"] = {cronid=cronid,target=target,attacker=attacker}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 跨服加速
function socketHelper2:seawarserver_speed(callback,cronid)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.speed"
    tb["params"] = {cronid = cronid}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 返回加速
function socketHelper2:seawarserver_arrivebase(callback,cronid)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.arrivebase"
    tb["params"] = {cronid = cronid, use=1}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 搬家
function socketHelper2:seawarserver_basemove(callback,x,y)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.basemove"
    tb["params"] = {}
    if x and y then
        tb["params"] = {target={x,y}}
    end
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 使用主动技能
function socketHelper2:seawarserver_useskill(callback,sid)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.useskill"
    tb["params"] = {sid = sid}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 撤退
function socketHelper2:seawarserver_back(callback,cronid)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.back"
    tb["params"] = {cronid = cronid}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 侦察
function socketHelper2:seawarserver_scout(callback,targetid)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.scout"
    tb["params"] = {targetid = targetid}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 地图上所有生效的线
function socketHelper2:seawarserver_getlines(callback)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.getlines"
    tb["params"] = {}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 战场内查看排行榜信息
function socketHelper2:seawarserver_ranklist(callback)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.ranklist"
    tb["params"] = {}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 获取战报列表
function socketHelper2:seawarserver_getlist(callback, id)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.getlist"
    tb["params"] = {id=id}
    self:addBaseInfo(tb)
    socketHelper2:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 播放战斗动画
function socketHelper2:seawarserver_report(callback, id)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.report"
    tb["params"] = {id=id}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 技能s1主动收取技能收益
function socketHelper2:seawarserver_resource(callback)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.resource"
    tb["params"] = {}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 限时矿刷新
function socketHelper2:seawarserver_refresh(callback, count)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.refresh"
    tb["params"] = {count=count}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 王城占领者同步一下排行榜
function socketHelper2:seawarserver_updatewtime(callback)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.updatewtime"
    tb["params"] = {}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 寻怪
function socketHelper2:seawarserver_monster(callback,x1,y1,x2,y2)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.monster"
    tb["params"] = {x1=x1,y1=y1,x2=x2,y2=y2}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 幻海争锋 请求当前出征队列
function socketHelper2:seawarserver_getattack(callback)
    local tb = {}
    tb["cmd"] = "seawarserver.opt.getattack"
    tb["params"] = {}
    self:addBaseInfo(tb)
    self:addBaseInfo_hhzf(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr, callback, tb["cmd"])
end



