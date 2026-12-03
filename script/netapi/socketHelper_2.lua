
--socketHelper太长, 所以后续的拆出到这里来

--区域战, 进入战场, 初始化数据
--inifFlag: 是否是第一次初始化数据
function socketHelper:localWarRefresh(initFlag,aid,callback,showLoading)
	local tb = {}
	tb["cmd"]="areawar.get"
	tb["params"]={aid=aid}
	if(initFlag)then
		tb["params"]["init"]=1
	end
	self:addBaseInfo(tb)
	local requestStr = G_Json.encode(tb)
	print("区域战初始化战场数据",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"],showLoading)
end

--区域战玩家移动
function socketHelper:localWarMove(aid,targetID,callback)
	local tb={}
	tb["cmd"]="areawar.move"
	tb["params"]={aid=aid,target=targetID}
	self:addBaseInfo(tb)
	local requestStr=G_Json.encode(tb)
	print("区域战移动",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战复活
function socketHelper:localWarRevive(aid,uid,callback)
	local tb={}
	tb["cmd"]="areawar.revive"
	tb["params"]={aid=aid,uid=uid}
	self:addBaseInfo(tb)
	local requestStr=G_Json.encode(tb)
	print("区域战复活",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战发送指挥命令
function socketHelper:localWarOrder(aid,uid,order,callback)
	local tb={}
	tb["cmd"]="areawar.sendcommand"
	tb["params"]={aid=aid,uid=uid,command=order}
	self:addBaseInfo(tb)
	local requestStr=G_Json.encode(tb)
	print("区域战发送指挥命令",requestStr)
	self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战报名
--param aid: 军团ID
--param point: 投拍军团资金
function socketHelper:areawarApply(aid,point,callback)
    local tb = {}
    tb["cmd"]="areawar.apply"
    tb["params"]={aid=aid,point=point}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战报名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战报名信息
--param aid: 军团ID
function socketHelper:areawarGetapply(aid,callback)
    local tb = {}
    tb["cmd"]="areawar.getapply"
    tb["params"]={aid=aid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战报名信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战排行榜
--param aid: 军团ID
function socketHelper:areawarApplyrank(callback)
    local tb = {}
    tb["cmd"]="areawar.applyrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战设置职位
--param aid: 军团ID
--param jobid: 职位
--param memuid: 军团成员ID
function socketHelper:areawarSetjob(aid,jobid,memuid,callback)
    local tb = {}
    tb["cmd"]="areawar.setjob"
    tb["params"]={aid=aid,jobid=jobid,memuid=memuid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战设置职位",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战职位信息
--param aid: 军团ID
function socketHelper:areawarGetjobs(aid,callback)
    local tb = {}
    tb["cmd"]="areawar.getjobs"
    tb["params"]={aid=aid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战职位信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战王城的记录信息
function socketHelper:areawarGetcitylog(callback)
    local tb = {}
    tb["cmd"]="areawar.getcitylog"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战王城记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战部队信息
function socketHelper:areawarGetinfo(callback)
    local tb = {}
    tb["cmd"]="areawar.getinfo"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战部队信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战设置部队
-- wcount   连胜次数    waid  王城的军团id  acount  报名的数量
function socketHelper:areawarSetinfo(fleetinfo,hero,wcount,waid,acount,callback,equip,plane,sequipSkill,at)
    local tb = {}
    tb["cmd"]="areawar.setinfo"
    local troopsTb={fleetinfo=fleetinfo,hero=hero,wcount=wcount,waid=waid,acount=acount,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_QYZ1)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("区域战设置部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--战报列表
function socketHelper:areawarList(type,id,aid,callback)
    local tb = {}
    tb["cmd"]="areawar.list"
    tb["params"]={type=type,id=id,aid=aid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("战报列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--战报播放
function socketHelper:areawarReport(type,id,callback)
    local tb = {}
    tb["cmd"]="areawar.report"
    tb["params"]={type=type,id=id}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("战报播放",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--功绩排行榜
function socketHelper:areawarDonatelist(aid,uid,page,callback)
    local tb = {}
    tb["cmd"]="areawar.donatelist"
    tb["params"]={aid=aid,uid=uid,page=page}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("功绩排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--区域战获取当前部队
function socketHelper:areawarGettroops(aid,uid,callback)
    local tb = {}
    tb["cmd"]="areawar.gettroops"
    tb["params"]={aid=aid,uid=uid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("获取当前部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团副本一键领取奖励    uid：userID    expend:是否花费贡献
function socketHelper:achallengeGetRewardAll(uid,expend,callback,bossBoxNum)
    local tb = {}
    tb["cmd"]="achallenge.getrewardall"
    tb["params"]={uid=uid,expend=expend,bcount=bossBoxNum}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("军团副本一键领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 月度签到领取奖励    action =1付费领奖  0免费领奖   day = 第几天的奖励
function socketHelper:monthlysignGetReward(action,day,callback)
    local tb = {}
    tb["cmd"]="active.monthlysign"
    tb["params"]={action=action,day=day}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("月度签到领取奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 万圣节大作战
-- 参数：
-- action 1 开炮消除，2 领取任务奖励
-- index 选中的位置id，tid 任务id，free 是否免费，true是，false不是
function socketHelper:activeWanshengjiedazuozhan(action,index,tid,free,callback)
    local tb={}
    tb["cmd"]="active.wanshengjiedazuozhan"
    tb["params"]={action=action,index=index,tid=tid,free=free}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("万圣节大作战",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--------------------以下为精英关卡(剧情战役)--------------------
-- 精英关卡战斗
function socketHelper:startBattleForElite(data,callback)
    local tb={}
    tb["cmd"]="schallenge.battle"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("进攻精英关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 打开精英关卡面板
function socketHelper:schallengelist(minsid,maxsid,callback)
    local tb={}
    tb["cmd"]="schallenge.list"
    tb["params"]={minsid=minsid,maxsid=maxsid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("打开精英关卡面板",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--查看关卡详情
function socketHelper:schallengeInfo(cid,callback)
    local tb = {}
    tb["cmd"]="schallenge.info"
    tb["params"]={cid = cid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("查看精英关卡详情",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--关卡扫荡 num 扫荡次数   repair 修复方式（nil, glodCost, gemCost）
function socketHelper:schallageRaid(data,callback)
    local tb={}
    tb["cmd"]="schallenge.raid"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("精英关卡扫荡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 购买精英关卡攻打次数  action为1时购买攻打次数，否则同步数据
function socketHelper:schallengeBuyElite(uid,action,callback)
    local tb = {}
    tb["cmd"]="schallenge.buyeite"
    tb["params"]={uid=uid,action=action}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("购买精英关卡攻打次数",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

---------------------------------------------------------
--更改战报的锁定状态 eid 战报id
function socketHelper:reportLock(eid,mlock,callback)
    local tb={}
    tb["cmd"]="mail.lockmail"
    tb["params"]={eid=eid,mlock=mlock}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("更改战报的锁定状态",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-------------------------配件相关-------------------------
--配件突破 stayLv:是否保留改造等级 1为保留，需要花费金币
function socketHelper:accessoryEvolution(tankID,partID,callback,stayLv)
    local tb={}
    tb["cmd"]="accessory.breach"
    tb["params"]={type=tankID,ptype=partID,b=stayLv}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件突破",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--配件科技升级
function socketHelper:accessoryTechUpgrade(tankID,partID,techID,callback)
    local tb={}
    tb["cmd"]="accessory.upgradetech"
    tb["params"]={type=tankID,ptype=partID,sid=techID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件科技升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--配件科技更换
function socketHelper:accessoryTechChange(tankID,partID,techID,callback)
    local tb={}
    tb["cmd"]="accessory.changetech"
    tb["params"]={type=tankID,ptype=partID,sid=techID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件科技更换",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--战术研讨 action 1 发表意见 2 提起抗议 3 结束研讨
--        tid 1 普通意见 2 集中讨论
function socketHelper:zhanshuyantao(action,callback,tid,free)
    local tb={}
    tb["cmd"]="active.zhanshuyantao"
    tb["params"]={action=action,tid=tid,free=free}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("战术研讨~~",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--勇往直前活动
--param action: 1 领取关卡通过奖励 2 领取每日任务奖励
--param sid: s1，s2  领取第几关的奖励
function socketHelper:activityMoveForwardReward(action,sid,callback)
    local tb={}
    tb["cmd"]="active.yongwangzhiqian"
    tb["params"]={action=action,sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("勇往直前活动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--百福献礼
function socketHelper:activityHundredactiveReward(idx,callback)
    local tb={}
    tb["cmd"]="active.hundredactive"
    tb["params"]={idx=idx}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("百福献礼购买~",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--配件绑定
function socketHelper:accessoryBind(tankID,partID,callback)
    local tb={}
    tb["cmd"]="accessory.band"
    tb["params"]={type=tankID,ptype=partID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件绑定",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--配件道具合成新道具
--param count: 合成的数目
function socketHelper:accessoryComposeProp(count,callback)
    local tb={}
    tb["cmd"]="accessory.change"
    tb["params"]={count=count}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件道具合成新道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end  

function socketHelper:noteReadByshowType(callback)
    local tb={}
    tb["cmd"]="notice.readbyshowtype"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
----------------------------------------------------------
function socketHelper:searchEasterEggExchange(callback,id)
    local tb={}
    tb["cmd"]="active.searcheasteregg"
    tb["params"]={idx=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:easterEggGetReward(callback,id)
    local tb={}
    tb["cmd"]="active.eastergift"
    tb["params"]={idx=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 军团科技  一键捐献
-- param sid: 科技id
function socketHelper:oneKeyDonate(aid,uid,sid,callback)
    local tb={}
    tb["cmd"]="alliance.donateall"
    tb["params"]={aid=aid,uid=uid,sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团一键捐献",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-----------以下新军团战------------
--新军团战报名
--param aid: 报名的军团ID
--param point: 报名投拍的军团资金数
--param areaid: 投标的城市ID
function socketHelper:alliancewarnewApply(aid,point,areaid,callback)
    local tb={}
    tb["cmd"]="alliancewarnew.apply"
    tb["params"]={aid=aid,point=point,areaid=areaid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战报名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--新军团战设置部队
function socketHelper:alliancewarnewSetinfo(fleetinfo,hero,callback,equip,plane,sequipSkill,at)
    local tb={}
    tb["cmd"]="alliancewarnew.setinfo"
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_JTZ2)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战设置部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--获取军团战某个城市的报名信息
--param cityID: 要获取信息的城市ID
function socketHelper:alliancewarnewGetCityInfo(paramAid,cityID,callback)
    local tb={}
    tb["cmd"]="alliancewarnew.applyrank"
    tb["params"]={aid=paramAid,areaid=cityID}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战城市报名信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--获取新军团的报名和占领信息
--param paramAid: 军团的ID
--(只是开放的战场是两个,开战时间只有一个)
function socketHelper:alliancewarnewGetapply(paramAid,callback)
    local tb={}
    tb["cmd"]="alliancewarnew.getapply"
    tb["params"]={aid=paramAid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团的报名和占领信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 新军团战购买BUFF
function socketHelper:alliancewarnewBuybuff(buff,callback,positionId)
    local tb={}
    tb["cmd"]="alliancewarnew.buybuff"
    tb["params"]={buff=buff,positionId=positionId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战购买BUFF",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 新军团战重新集结 placeId 小地点 [1-9] postionId 大战场 [1-8]
function socketHelper:alliancewarnewRegroup(placeId,positionId,callback)
    local tb={}
    tb["cmd"]="alliancewarnew.regroup"
    tb["params"]={placeId="h"..placeId,positionId=positionId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战重新集结",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 新军团战获取战场信息 positionId 大战场 [1-4]
function socketHelper:alliancewarnewGet(positionId,init,callback)
    local tb={}
    tb["cmd"]="alliancewarnew.get"
    tb["params"]={positionId=positionId,init=init}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战获取战场信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 新军团战战斗 placeId 小地点 [1-9] positionId 大战场 [1-8] useGem 是否直接金币直接战斗 fleetinfo 部队信息，与其它战斗格式一样
function socketHelper:alliancewarnewBattle(placeId,positionId,useGem,fleetinfo,callback,hero,at)
    local tb={}
    tb["cmd"]="alliancewarnew.battle"
    local troopsTb={placeId="h"..placeId,positionId=positionId,useGem=useGem,fleetinfo=fleetinfo,hero=hero, at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_JTZ1)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战斗",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 新军团战加速集结
function socketHelper:alliancewarnewBuycdtime(callback)
    local tb={}
    tb["cmd"]="alliancewarnew.buycdtime"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战加速集结",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 新军团战战报
function socketHelper:alliancewarnewGetbattlelog(warid,type,aid,uid,minTs,maxTs,callback)
    local tb={}
    tb["cmd"]="alliancewarnew.getbattlelog"
    tb["params"]={warid=warid,type=type,aid=aid,uid=uid,minTs=minTs,maxTs=maxTs}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新军团战战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-----------以上新军团战------------

-----------以下是领奖中心-----------
-- 获取奖励中心数据
function socketHelper:getRewardCenterList(page,limit,callback)
    local tb = {}
    tb["cmd"]="rewardcenter.getlist"
    tb["params"]={page=page,limit=limit}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("获取奖励中心数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 领取奖励中心的奖励
function socketHelper:getRewardCenterReward(ids,callback)
    local tb = {}
    tb["cmd"]="rewardcenter.receive"
    tb["params"]={ids=ids}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("领取奖励中心的奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-----------以上是领奖中心-----------
--异元战场获取报名信息
function socketHelper:userwarGetapply(callback)
    local tb={}
    tb["cmd"]="userwar.getapply"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场获取报名信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--异元战场报名和设置部队
function socketHelper:userwarApply(fleetinfo,hero,callback,equip,plane,sequipSkill,at)
    local tb={}
    tb["cmd"]="userwar.apply"
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_YYZX)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场报名和设置部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end

--异次元战场初始化战场
function socketHelper:dimensionalWarRefresh(callback)
    local tb = {}
    tb["cmd"]="userwar.getmap"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场初始化战场",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场移动
--param line: 第几行
--param row: 第几列
function socketHelper:dimensionalWarMove(line,row,callback)
    local tb = {}
    tb["cmd"]="userwar.move"
    tb["params"]={x=line,y=row}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场移动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场停留
--param type: 1普通休整，2高级休整
function socketHelper:dimensionalWarStay(type,callback)
    local tb = {}
    tb["cmd"]="userwar.stay"
    tb["params"]={action=type}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场停留",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场探索
--param type: 1普通探索，2高级探索
function socketHelper:dimensionalWarSearch(type,callback)
    local tb = {}
    tb["cmd"]="userwar.discovery"
    tb["params"]={action=type}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场探索",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场躲猫猫
function socketHelper:dimensionalWarHide(callback)
    local tb = {}
    tb["cmd"]="userwar.hide"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场躲猫猫",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场设置陷阱
--param type: 1陷阱 2污染
function socketHelper:dimensionalWarTrap(type,callback)
    local tb = {}
    tb["cmd"]="userwar.settrap"
    tb["params"]={action=type}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场设置陷阱",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场选择战斗
function socketHelper:dimensionalWarFight(callback)
    local tb = {}
    tb["cmd"]="userwar.readybattle"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场选择战斗",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场补给 补充体力
function socketHelper:dimensionalWarBuyEnergy(callback)
    local tb = {}
    tb["cmd"]="userwar.buyenergy"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场补给 补充体力",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场补给 补充部队
function socketHelper:dimensionalWarBuyTroop(callback)
    local tb = {}
    tb["cmd"]="userwar.addtroops"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场补给 补充部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异次元战场补给 清除异常状态
function socketHelper:dimensionalWarBuyDebuff(callback)
    local tb = {}
    tb["cmd"]="userwar.clearStatus"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异次元战场补给 清除异常状态",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异元战场商店购买
function socketHelper:userwarBuy(tId,callback)
    local tb={}
    tb["cmd"]="userwar.buy"
    tb["params"]={tId=tId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场商店购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--异元战场积分明细
function socketHelper:userwarGetpointlog(callback)
    local tb={}
    tb["cmd"]="userwar.getpointlog"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场积分明细",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--异元战场事件列表
function socketHelper:userwarGeteventlist(bid,maxeid,mineid,callback)
    local tb={}
    tb["cmd"]="userwar.geteventlist"
    tb["params"]={bid=bid,maxeid=maxeid,mineid=mineid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场事件列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--异元战场排行榜
-- status=0 生者
--       =1 是亡者
--       如果我沒在排行榜內 顯示排名100  生者積分就是point1   亡者積分 point2
function socketHelper:userwarRanklist(status,callback)
    local tb={}
    tb["cmd"]="userwar.ranklist"
    tb["params"]={status=status}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--异元战场战报
function socketHelper:userwarGetreport(id,callback)
    local tb={}
    tb["cmd"]="userwar.getreport"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异元战场战报",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end

-- 经验书转成经验（一键使用经验书）
function socketHelper:bookChangeExp(pids,callback)
    local tb={}
    tb["cmd"]="hero.useprop"
    tb["params"]={pids=pids}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("经验书转成经验",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end

-- 一键升级将领
function socketHelper:oneUpgradeHero(level,hid,callback)
    local tb={}
    tb["cmd"]="hero.addheroexp"
    tb["params"]={level=level,hid=hid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("一键升级将领",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end

--跨服战设置部队出战顺序
function socketHelper:serverWarSetline(line,callback)
    local tb={}
    tb["cmd"]="cross.setline"
    tb["params"]={line=line}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("跨服战设置部队出战顺序",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--雷达搜索
-- "action": 1, 1是侦察基地，2是侦察采矿部队
-- "targetName": "fdsfsdf"
-- "lastTs": 没有就是0，action==2时，上侦查部队的时间
function socketHelper:mapRadarscan(action,targetName,lastTs,callback)
    local tb={}
    tb["cmd"]="map.radarscan"
    tb["params"]={action=action,targetName=targetName,lastTs=lastTs}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("雷达搜索",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--红包赠送
-- "fUid": 3000216, - 好友ID
-- "pid": 3306 - 赠送的道具ID
function socketHelper:friendsSend(fUid,pid,callback)
    local tb={}
    tb["cmd"]="friends.send"
    tb["params"]={fUid=fUid,pid=pid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("红包赠送",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 批量赠送红包
-- action: 1获取玩家可领取剩余数  2批量赠送红包
-- fUids:  玩家id或者赠送列表如{uid,num}
function socketHelper:friendsSendRedBag(action,uid,pid,callback)
    local tb={}
    tb["cmd"]="friends.send"
    if action==1 then
        tb["params"]={action=action,fUid=uid,pid=pid}
    else
        tb["params"]={action=action,fUids=uid,pid=pid}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("批量赠送红包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-----------以下为世界争霸----------
--世界争霸初始化数据
function socketHelper:worldWarInit(callback)
    local tb={}
    tb["cmd"]="worldwar.crossinit"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸初始化数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸报名
--param type: 1是NB赛，2是SB赛
function socketHelper:worldWarSign(type,callback)
    local tb={}
    tb["cmd"]="worldwar.apply"
    tb["params"]={join=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸报名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸设置部队
--line：1，2，3场次部队 fleetinfo：部队
function socketHelper:worldwarSetinfo(line,fleetinfo,aName,hero,clear,callback,equip,plane,sequipSkill,at)
    local tb={}
    tb["cmd"]="worldwar.setinfo"
    local troopsTb={line=line,fleetinfo=fleetinfo,aName=aName,hero=hero,clear=clear,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_WORLDWAR1-1+line)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸设置部队",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--设置策略和出阵顺序
-- strategy={1，2，3} 策略值
-- line   ={3,2,1} 每只部队出阵顺序
function socketHelper:worldwarSetstrategy(line,strategy,callback)
    local tb={}
    tb["cmd"]="worldwar.setstrategy"
    tb["params"]={line=line,strategy=strategy}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("设置策略和出阵顺序",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸对阵表
--param type: 1NB, 2SB
function socketHelper:worldwarSchedule(type,callback)
    local tb={}
    tb["cmd"]="worldwar.schedule"
    tb["params"]={jointype=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸对阵表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸献花
-- matchId，本期世界争霸id "matchId":"b319"
-- detailId，matchId_第几轮_g+第几场 "detailId":"b319_6_g1"
-- joinUser，用户Id
-- type，1 大师，2 精英
function socketHelper:worldwarBet(matchId,detailId,joinUser,type,callback)
    local tb={}
    tb["cmd"]="worldwar.bet"
    tb["params"]={matchId=matchId,detailId=detailId,joinUser=joinUser,jointype=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸献花",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸献花领奖
-- matchId，本期世界争霸id "matchId":"b319"
-- detailId，matchId_第几轮_g+第几场 "detailId":"b319_6_g1"
-- joinUser，用户Id
-- type，1 大师，2 精英
function socketHelper:worldwarGetbetreward(matchId,detailId,joinUser,type,callback)
    local tb={}
    tb["cmd"]="worldwar.getbetreward"
    tb["params"]={matchId=matchId,detailId=detailId,joinUser=joinUser,jointype=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸献花领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸购买物品
-- matchId，本期世界争霸id "matchId":"b319"
-- sType，"pShopItems" or aShopItems 普通商店或者精品商店
-- tId，对应配置表的下标Id
function socketHelper:worldwarBuy(matchId,sType,tId,callback)
    local tb={}
    tb["cmd"]="worldwar.buy"
    tb["params"]={matchId=matchId,sType=sType,tId=tId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸购买物品",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸积分明细
-- jointype，参加精英组还是大师组，没参加传0
function socketHelper:worldwarRecord(jointype,callback)
    local tb={}
    tb["cmd"]="worldwar.record"
    tb["params"]={jointype=jointype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸积分明细",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--世界争霸战斗记录
-- matchType 1大师，2精英
-- bid 比赛Id
-- round 第几轮
-- pos  每轮的第几场 g1 g3
-- inning 三局比赛的第几场
function socketHelper:worldwarReport(matchType,bid,round,pos,inning,callback)
    local tb={}
    tb["cmd"]="worldwar.report"
    tb["params"]={matchType=matchType,bid=bid,round=round,pos=pos,inning=inning}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("世界争霸战斗记录",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-----------以上为世界争霸----------

-----------以上为世界争霸----------

---------------- 以下为军事演习改版新增 ------------------
--新军事演习 商店
function socketHelper:shamBattleGetshop(callback)
local tb={}
tb["cmd"]="military.getshop"
tb["params"]={}
self:addBaseInfo(tb)
local requestStr=G_Json.encode(tb)
print("新军事演习 商店",requestStr)
self:sendRequest(requestStr,callback,tb["cmd"])
end

--军演商店购买
function socketHelper:shamBattleBuy(id,pid,count,callback)
local tb={}
tb["cmd"]="military.buyshop"
tb["params"]={id=id,pid=pid,count=count}
self:addBaseInfo(tb)
local requestStr=G_Json.encode(tb)
print("军演商店购买",requestStr)
self:sendRequest(requestStr,callback,tb["cmd"])

end

-- 军演 手动刷新
function socketHelper:shamBattleRefshop(callback)
local tb = {}
tb["cmd"]="military.refshop"
tb["params"]={}
self:addBaseInfo(tb)
local requestStr = G_Json.encode(tb)
print("军演 手动刷新商店",requestStr)
self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军演 手动刷新
function socketHelper:shamBattleGetScoreReward(pid,callback)
local tb = {}
tb["cmd"]="military.dayreward"
tb["params"]={pid=pid}
self:addBaseInfo(tb)
local requestStr = G_Json.encode(tb)
print("军演 领取积分奖励",requestStr)
self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军演 批量领取积分奖励
function socketHelper:shamBattleBatchGetScoreReward(callback)
    local tb = {}
    tb["cmd"]="military.getallrwd"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
    

-- 军演 得到攻打玩家信息
function socketHelper:shamBattleGetFleetInfo(tid,callback)
local tb = {}
tb["cmd"]="military.getinfo"
tb["params"]={tid=tid}
self:addBaseInfo(tb)
local requestStr = G_Json.encode(tb)
print("军演 得到攻打玩家信息",requestStr)
self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军演 刷新攻击列表
function socketHelper:shamBattleRefreshAttaklist(callback)
local tb = {}
tb["cmd"]="military.reflist"
tb["params"]={}
self:addBaseInfo(tb)
local requestStr = G_Json.encode(tb)
print("军演 刷新攻击列表",requestStr)
self:sendRequest(requestStr,callback,tb["cmd"])
end
---------------- 以上为军事演习改版新增 ------------------



----------- 以下为超级装备 -----------

-- 超级装备进阶
-- elist：装备列表
-- useGems：是否使用钻石
function socketHelper:superEquipAdvance(elist,useGems,callback)
    local tb={}
    tb["cmd"]="sequip.upgrade"
    tb["params"]={elist=elist,useGems=useGems}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("超级装备进阶",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--type 获取消耗稀土还是钻石   num 是抽1次 还是5次
function socketHelper:superEquipGet(type,num,callback)
    local tb={}
    tb["cmd"]="sequip.addequip"
    tb["params"]={action=type,count=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("超级装备获取",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 超级装备升级
-- eid：装备id
function socketHelper:superEquipLevelUp(eid,useGems,callback)
    local tb={}
    tb["cmd"]="sequip.levelup"
    tb["params"]={eid=eid,useGems=useGems}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("超级装备升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 超级装备分解
-- elist：装备列表
function socketHelper:superEquipDecompose(eid,callback)
    local tb={}
    tb["cmd"]="sequip.resolve"
    tb["params"]={eid=eid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("超级装备单个分解",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 超级装备批量分解
-- elist：装备列表
function socketHelper:superEquipBulkSale(clist,callback)
    local tb={}
    tb["cmd"]="sequip.resolve"
    tb["params"]={clist=clist}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("超级装备批量分解",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 刷新超级装备生产钻石邮件
function socketHelper:refreshGemsMail(callback)
    local tb={}
    tb["cmd"]="sequip.checkaward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("刷新超级装备生产钻石邮件",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
----------- 以上为超级装备 -----------
--叛军初始化数据
function socketHelper:alliancerebelGet(callback,isGet)
    local tb={}
    tb["cmd"]="alliancerebel.get"
    tb["params"]={}
    if(isGet)then
        tb["params"]={get=isGet}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("叛军初始化数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--侦查叛军
function socketHelper:mapRebelscout(target,callback,captchaIndex)
    local tb={}
    tb["cmd"]="map.rebelscout"
    tb["params"]={target=target,captcha=captchaIndex}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("侦查叛军",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--叛军购买体力
function socketHelper:rebelBuyEnergy(buyNum,cost,callback)
    local tb={}
    tb["cmd"]="alliancerebel.buyenergy"
    tb["params"]={num=buyNum,cost=cost}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("叛军购买体力",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

----------- 以下为异星矿场 -----------
--请求获取异星矿场地图数据
function socketHelper:getAlienMinesMap(x1,y1,x2,y2,callback)
    local tb={}
    tb["cmd"]="map.get"
    tb["params"]={x1=x1,y1=y1,x2=x2,y2=y2,map=2}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("请求获取异星矿场地图数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--进攻异星矿场
function socketHelper:alienMinesAttackTroop(targetid,fleetinfo,isGather,isHelp,callback,hero,apc)
    local tb={}
    tb["cmd"]="alienmine.attack"
    tb["params"]={targetid=targetid,fleetinfo=fleetinfo,isGather=isGather,isHelp=isHelp,hero=hero,apc=apc}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("进攻异星矿场",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场侦查
function socketHelper:alienMinesScout(target,callback)
    local tb={}
    tb["cmd"]="map.alienscout"
    tb["params"]={target=target}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场侦查",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场部队返回
function socketHelper:alienMinesTroopBack(cid,callback)
    local tb={}
    tb["cmd"]="alienmine.back"
    tb["params"]={cid=cid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场部队返回",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场获取排行榜
function socketHelper:alienMinesGetRank(method,callback)
    local tb={}
    tb["cmd"]="alienmine.ranklist"
    tb["params"]={method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场 获取排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场所有部队返回
function socketHelper:alienMinesTroopBackAll(callback)
    local tb={}
    tb["cmd"]="alienmine.backall"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场所有部队返回",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场信息
function socketHelper:alienMinesGet(callback)
    local tb={}
    tb["cmd"]="alienmine.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场获得排名奖励
function socketHelper:alienMinesGetRankReward(callback)
    local tb={}
    tb["cmd"]="alienmine.rankreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场 获得排名奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--异星矿场获得敌人信息
function socketHelper:alienMinesGetEnemyInfo(oid,callback)
    local tb={}
    tb["cmd"]="user.getinfo"
    tb["params"]={uid=oid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星矿场 获得敌人信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
----------- 以上为异星矿场 -----------

----------- 以下为异星商店 -----------

-- 异星商店刷新货品数据
-- action：手动刷新的标记 1=定时刷新  2=手动刷新
function socketHelper:alienShopRefresh(action,callback,index,reward)
    local tb={}
    tb["cmd"]="alien.buyshop"
    tb["params"]={action=action,index=index,reward=reward}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星商店 刷新货品",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

----------- 以上为异星商店 -----------

--刷新将领试炼任务列表 action=0 刷新任务 type=0 免费刷新，=1钻石刷新，=2 友善值刷新
--action=1接受任务  type 任务索引;
--action=2 领取奖励  type 第几个箱子;
--action=3 查看日志，
--action=4 返回某玩家的任务，type 玩家Id;
function socketHelper:heroTrialDataGet(action,ctype,callback)
    local tb={}
    tb["cmd"]="hero.anneal"
    tb["params"]={action=action,type=ctype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取将领试炼数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--~~~~~~~~~~~~~~~~~~~~~~~将领装备相关~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--获取将领装备信息,hc=1返回装备探索数据
function socketHelper:getHeroEquip(callback,hc)
    local tb={}
    tb["cmd"]="equip.get"
    tb["params"]={hc=hc}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取装备信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--获取装备探索关卡数据
function socketHelper:getEquipExploreList(minsid,maxsid,callback)
    local tb={}
    tb["cmd"]="hchallenge.list"
    tb["params"]={minsid=minsid,maxsid=maxsid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("装备探索列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--扫荡准备探索关卡action 1 单次扫荡，0为剩余全部次数，sid关卡id
function socketHelper:equipMultiplebattle(data,callback,ifShowLoading)
    local tb={}
    tb["cmd"]="hchallenge.multiplebattle"
    tb["params"]=data--{action=action,sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("扫荡装备关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],ifShowLoading)
end
--装备探索打关卡
function socketHelper:equipbattle(data,callback)
    local tb={}
    tb["cmd"]="hchallenge.battle"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("装备探索打关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--查看装备探索关卡详情
function socketHelper:echallengeInfo(eid,callback)
    local tb = {}
    tb["cmd"]="hchallenge.info"
    tb["params"]={cid = eid}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("查看装备探索详情",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--强化装备(hid：英雄id，pid:装备id,method:1单次强化，2一键强化)
function socketHelper:equipUpgrade(hid,pid,method,callback)
    local tb={}
    tb["cmd"]="equip.upgrade"
    tb["params"]={hid=hid,pid=pid,method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("强化装备",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--装备升品阶(hid：英雄id，pid:装备id)
function socketHelper:equipAdvance(hid,pid,callback)
    local tb={}
    tb["cmd"]="equip.advance"
    tb["params"]={hid=hid,pid=pid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("装备升品阶",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--装备觉醒(hid：英雄id，pid:装备id)
function socketHelper:equipAwaken(hid,pid,callback)
    local tb={}
    tb["cmd"]="equip.awaken"
    tb["params"]={hid=hid,pid=pid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("装备觉醒",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--免费加速升级建筑
function socketHelper:freeUpgradeBuild(bid,btype,callback)
    local tb={}
    tb["cmd"]="building.freespeedup"
    tb["params"]={bid=bid,buildType=btype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("免费加速建筑升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--免费加速科技研究
function socketHelper:freeUpgradeTech(tid,callback)
    local tb={}
    tb["cmd"]="tech.freespeedup"
    tb["params"]={tid=tid,slotid=technologySlotVoApi:getSlotByTid(tid).slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("免费加速科技研究",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--科技升级发送军团协助
function socketHelper:techAlliancehelp(slotid,callback)
    local tb={}
    tb["cmd"]="tech.alliancehelp"
    tb["params"]={slotid=slotid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("科技升级发送军团协助",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--建筑升级发送军团协助
function socketHelper:buildingAlliancehelp(bid,btype,callback)
    local tb={}
    tb["cmd"]="building.alliancehelp"
    tb["params"]={bid=bid,buildType=btype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("建筑升级发送军团协助",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--军团协助帮助列表
function socketHelper:allianceHelplist(maxid,minid,callback)
    local tb={}
    tb["cmd"]="alliance.helplist"
    tb["params"]={maxid=maxid,minid=minid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团协助帮助列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--军团协助帮助
function socketHelper:allianceHelp(id,callback)
    local tb={}
    tb["cmd"]="alliance.help"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("军团协助帮助",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end
--获取自己的帮助列表和帮助信息
function socketHelper:allianceMyhelp(type,callback)
    local tb={}
    tb["cmd"]="alliance.myhelp"
    tb["params"]={type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取自己的帮助列表和帮助信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])    
end

function socketHelper:request(cmd,params,callback)
    local tb={}
    tb["cmd"]=cmd
    tb["params"]=params
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("requestStr-->",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],false)
end
--装备研究type =1 是免费的  =2 是不免费的（pid=1是使用道具抽奖否则是花钱的）  =3是十连抽只花钱
function socketHelper:equipLottery(type,pid,callback)
    local tb={}
    tb["cmd"]="equip.lottery"
    tb["params"]={type=type,pid=pid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("装备研究",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--装备关卡购买重置次数
function socketHelper:equipBuyrestnum(sid,callback)
    local tb={}
    tb["cmd"]="hchallenge.buyrestnum"
    tb["params"]={sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("购买重置次数",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--装备关卡领取章节奖励
function socketHelper:equipGetReward(sid,callback)
    local tb={}
    tb["cmd"]="hchallenge.getreward"
    tb["params"]={sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取章节奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 觉醒商店 购买
function socketHelper:awakeShopBuy(tId,callback,num)
    local tb={}
    tb["cmd"]="equip.buy"
    tb["params"]={tId=tId,num = num or 1}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("觉醒商店 购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 远征 扫荡
function socketHelper:expeditionRaid(callback)
    local tb = {}
    tb["cmd"]="expedition.raid"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("远征 扫荡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 远征 手动刷新
function socketHelper:expeditionRefshop(callback)
    local tb = {}
    tb["cmd"]="expedition.refshop"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("远征 手动刷新商店",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:urlEncodeMessege(str,callback)
    local tb = {}
    tb["cmd"]="user.urlencode"
    tb["params"]={message=str}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("Android 聊天翻译",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 多选一道具
-- propId：此道具id
-- selectId：选择某个道具的id
-- selectNum：选择的道具数量
function socketHelper:useMutiSelectOneProp(propId,selectId,selectNum,callback,usenum)
    local tb = {}
    tb["cmd"]="prop.use"
    tb["params"]={pid=propId,select=selectId,selectnum=selectNum}
    if usenum then
        tb["params"]["count"] = usenum
    end
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("使用 多选一礼包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 春节攀升计划活动
-- cmd : active.chunjiepansheng
-- action 
-- 1 领取任务点奖励 参数:tid 1~n 领取第几档
-- 2 领取每日任务奖励 参数:day 1~n ，tid 任务id 第几天的第几档
-- 3 领取每日所有任务完成宝箱奖励 参数: day 1~n 第几天
function socketHelper:acChunjiepanshengTaskReward(action,day,tid,callback,type)
    local tb={}
    tb["cmd"]="active.chunjiepansheng"
    tb["params"]={action=action,day=day,tid=tid,type=type}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("春节攀升 奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 获取新年除夕之夜活动的信息
function socketHelper:getNewYearEvaInfo(callback,isloading)
    local tb={}
    tb["cmd"]="active.newyeareva"
    tb["params"]={action="get"}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("新年除夕之夜活动的信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],isloading)
end

function socketHelper:attackEvaTank(attackHeros,tankFleetinfo,attackCost,callback,emblemID,planePos,airship)
    local tb={}
    tb["cmd"]="active.newyeareva"
    tb["params"]={action="attack",hero=attackHeros,fleetinfo=tankFleetinfo,gems=attackCost,equip=emblemID,plane=planePos,airship=airship}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("带部队攻击年兽",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- action 操作类型  rand 抽奖    getlog 获取日志   task 任务
-- free 是否免费
-- num    抽奖次数
-- method 任务id
function socketHelper:acYunShiYeLian(action,free,num,method,callback)
    local tb={}
    tb["cmd"]="active.yunshiyelian"
    tb["params"]={action=action,free=free,num=num,method=method}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("acYunShiYeLian",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

function socketHelper:firecrackerAttack(attackType,callback)
    local tb={}
    tb["cmd"]="active.newyeareva"
    tb["params"]={action="firecracker",method=attackType}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("爆竹攻击年兽",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 除夕活动排行榜
-- action:1."ranklist"排行榜，2."rankreward"排行榜领奖
-- method=1 单次排行榜，2 累计排行榜
-- rank 名次，排行榜领奖前后台校验
function socketHelper:activeNewyeareva(action,method,rank,callback)
    local tb={}
    tb["cmd"]="active.newyeareva"
    tb["params"]={action=action,method=method,rank=rank}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("除夕活动排行榜和领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--名将活动抽奖以及获取抽奖记录的接口
function socketHelper:epichero(trainType,isFree,num,callback)
    local tb={}
    tb["cmd"]="active.epichero"
    tb["params"]={action=trainType,free=isFree,num=num}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("名将活动抽奖以及获取抽奖记录的接口",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
function socketHelper:getNewVersionReward(callback)
    local tb={}
    tb["cmd"]="user.kios"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取版本更新的奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 群蜂来袭活动
-- @params action  1.舰船抽奖 2.获取抽奖日志
-- @params num (抽取次数1 or 10)
function socketHelper:qunfenglaixi(action,num,callback,aid)
    self:sendReq("active.qunfenglaixi", {action=action,num=num,aid=aid}, callback)
end

-- 累计消费活动
-- @params action  1.获取排行榜信息 2.领取档次奖励 3.领取排行榜奖励
-- @params tid 领取的档次奖励id
-- @params sid 玩家选择的多选奖励
-- active.leijixiaofei
function socketHelper:leijixiaofei(action,tid,sid,callback)
    local tb={}
    tb["cmd"]="active.leijixiaofei"
    tb["params"]={action=action,tid=tid,sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("累计消费活动",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 获取好友能收取红包的数量上限
function socketHelper:getFriendRedBagMax(callback,uid)
    local tb={}
    tb["cmd"]="user.kios"
    tb["params"]={uid=uid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("好友接收红包上限",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--  全线突围
function socketHelper:activityQxtw(cmd,rand,count,callback,tid)
    local tb={}
    tb["cmd"]=cmd
    tb["params"]={rand=rand,count=count,tid=tid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("全线突围",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--情人节配对
function socketHelper:loversDayRequest(action,rand,id,callback)
    self:sendReq(action,{rand = rand,id = id},callback)
end

--使用加速道具
--usegem 是否花费金币
--count 道具的使用数量

--根据pid的加速类型，传入下面的参数的含义分别是：
--建筑升级  bid 建筑ID
-- 生产或改造部队  bid 建筑id  slotid生产或改造队列id
-- 科技升级  slotid 科技升级队列ID
-- 战机革新技能研究加速 skillId
function socketHelper:useSpeedUpProp(pid,useGem,callback,count,bid,slotid,leftTime,skillId)
    local tb={}
    tb["cmd"]="prop.use"
    tb["params"]={pid=pid,useGem=useGem,count=count,bid= bid, slotid = slotid, lt=leftTime, sid=skillId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("使用加速道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-- 查找叛军位置（消耗军团贡献）
function socketHelper:findRebelPos(callback)
    local tb={}
    tb["cmd"]="map.scanrebel"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("查找叛军位置",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--绑定活动--升级领奖
function socketHelper:getBind_baselevelReward(level,callback)
    local tb={}
    tb["cmd"]="active.bindbaselevelreward"
    tb["params"]={level=level}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("绑定活动--升级领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-------------------------------以下是异星武器接口----------------------------------------------
-- 接口
-- 测试接口 alienweapon.weapon 参数：wlist（加武器 ,{ "aw1":[1,1],"aw2":[1,2] }） flist(加碎片，{“af1”:100})  plist(加材料， {“p1”:100}),   exp（加经验 ， exp=100）
function socketHelper:alienWeaponAddDataForTest(wlist,flist,plist,exp,callback)
    local tb = {}
    tb["cmd"]="alienweapon.weapon"
    tb["params"]={wlist=wlist,flist=flist,plist=plist,exp=exp}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器测试",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 武器碎片批量分解  参数: colorTb (要分解的颜色)
function socketHelper:alienWeaponResolve(colorTb,callback)
    local tb = {}
    tb["cmd"]="alienweapon.fragment"
    tb["params"]={color=colorTb,action=3}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器碎片批量分解",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 合成武器  alienweapon.addweapon  参数: fid ( 碎片id)
function socketHelper:alienWeaponCompose(fID,callback)
    local tb = {}
    tb["cmd"]="alienweapon.addweapon"
    tb["params"]={fid=fID}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器碎片合成",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 碎片分解  参数: fID ( 碎片id)
function socketHelper:alienWeaponFragmentDeCompose(fID,deNum,callback)
    local tb = {}
    tb["cmd"]="alienweapon.fragment"
    tb["params"]={action=1,fid=fID,num=deNum}--碎片分解  fid碎片分解id
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器碎片分解",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 武器分解  参数: wID ( 武器id)
function socketHelper:alienWeaponDeCompose(wID,callback)
    local tb = {}
    tb["cmd"]="alienweapon.reslove"
    tb["params"]={wid=wID}--武器分解
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器分解",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


-- 材料兑换  参数: pID ( 材料id)
function socketHelper:alienWeaponExchange(pID,callback)
    local tb = {}
    tb["cmd"]="alienweapon.fragment"
    tb["params"]={action=2,idx=pID}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器材料兑换",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 升级武器 alienweapon.levelup  参数：wid（武器id） addlvl（升N级）
function socketHelper:alienWeaponUpgrade(wID,lv,callback)
    local tb = {}
    tb["cmd"]="alienweapon.levelup"
    tb["params"]={wid=wID,addlvl=lv}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 强化武器 alienweapon.strengthen 参数：wid(武器id)
function socketHelper:alienWeaponAdvance(wID,callback)
    local tb = {}
    tb["cmd"]="alienweapon.strengthen"
    tb["params"]={wid=wID}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器进阶",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 装配武器 alienweapon.usedweapon 参数：wlist(武器id列表，{"aw1",0,"aw2","aw3",0,0} )
function socketHelper:alienWeaponWear(list,callback)
    local tb = {}
    tb["cmd"]="alienweapon.usedweapon"
    tb["params"]={wlist=list}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器装配",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 护航任务主接口
-- action: 1 刷新护航列表 ; 5初始化任务列表；6任务领奖；7任务放弃
function socketHelper:alienWeaponRefreshTradeList(callback,action,id)
    local tb = {}
    tb["cmd"]="alienweapon.tradetask"
    tb["params"]={action=action,id=id}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器 护航任务主接口",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 护航出征
function socketHelper:alienWeaponTradeAttack(callback,data)
    local tb={}
    tb["cmd"]="alienweapon.attack"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 护航出征",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 掠夺主接口
-- action: 1 刷新掠夺列表 ; 3抢夺对象详细信息;
function socketHelper:alienWeaponRefreshRobList(callback,action)
    local tb = {}
    tb["cmd"]="alienweapon.traderob"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("异星武器 刷新掠夺列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 掠夺玩家
function socketHelper:alienWeaponTradeRob(callback,troopsTb)
    local tb={}
    tb["cmd"]="alienweapon.battle"
    troopsTb=GF_reqAddTroops(troopsTb,G_FIGHT_TYPE_MYLD)
    tb["params"]=troopsTb
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 掠夺玩家",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 日志列表 
-- logtype: 1:抢夺日志 2:护航日志
-- content: 此参数非空，则list内的战报没有内容（content）
function socketHelper:alienWeaponReportList(callback,logtype,mineid,maxeid,isPage,content,ifShowLoading)
    local tb={}
    tb["cmd"]="alienweapon.getlog"
    tb["params"]={logtype=logtype,mineid=mineid,maxeid=maxeid,content=content}
    if isPage~=nil then
        tb["params"].isPage=isPage
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 日志列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],ifShowLoading)
end

-- 异星武器 日志内容 1:抢夺日志内容 2:护航日志内容
function socketHelper:alienWeaponReportContent(callback,logtype,eid)
    local tb={}
    tb["cmd"]="alienweapon.report"
    tb["params"]={logtype=logtype,id=eid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 日志内容",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 神秘海域 初始化
function socketHelper:alienWeaponExploreInit(callback)
    local tb={}
    tb["cmd"]="alienweapon.seaexplore"
    tb["params"]={action=5}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 初始化神秘海域",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 神秘海域 选择海域与难度
-- chapter:海域id
-- difficult:难度
function socketHelper:alienWeaponExploreSelectSea(callback,chapter,difficult)
    local tb={}
    tb["cmd"]="alienweapon.seaexplore"
    tb["params"]={action=1,chapter=chapter,type=difficult}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 选择海域难度",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 神秘海域 探索海岛关卡
-- cid:海岛（关卡）id
-- useGems:花费的钻石
function socketHelper:alienWeaponExploreIsland(callback,cid,useGems)
    local tb={}
    tb["cmd"]="alienweapon.seaexplore"
    tb["params"]={action=2,cid=cid,useGems=useGems}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 探索海岛关卡",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 退出海域
function socketHelper:alienWeaponExploreExitSea(callback)
    local tb={}
    tb["cmd"]="alienweapon.seaexplore"
    tb["params"]={action=3}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 退出海域",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 领取章节奖励
function socketHelper:alienWeaponExploreChapterReward(callback)
    local tb={}
    tb["cmd"]="alienweapon.seaexplore"
    tb["params"]={action=4}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 领取章节奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器 海岛boss战斗
function socketHelper:alienWeaponExploreBossBattle(callback,data)
    local tb={}
    tb["cmd"]="alienweapon.seabattle"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 海岛boss战斗",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星护航战报全部设置为已读
function socketHelper:alienWeaponReportReadAll(callback,logtype)
    local tb={}
    tb["cmd"]="alienweapon.readAll"
    tb["params"]={log_type=logtype}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("异星武器 战报全部设置为已读",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 异星武器神秘海域扫荡
function socketHelper:alienWeaponExploreRaid(callback,useGems)
    self:sendReq("alienweapon.exraid.raid",{useGems=useGems},callback)
end
-------------------------------以上是异星武器接口----------------------------------------------
function socketHelper:chongzhisonghongbao(tid,callback)
    local tb={}
    tb["cmd"]="active.rechargeredbag"
    tb["params"]={tid=tid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-------------------------------以下是装甲矩阵接口----------------------------------------------
--  装甲矩阵 获取装甲信息
function socketHelper:armorGet(callback)
    local tb={}
    tb["cmd"]="armor.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取装甲信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--  装甲矩阵 抽装甲
function socketHelper:armorRecruit(free,num,type,callback)
    local tb={}
    tb["cmd"]="armor.lottery"
    local auto
    if armorMatrixVoApi:getAutoKey() == 1 then
        auto = 1
    end
    tb["params"]={free=free,num=num,type=type,auto=auto}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)

    self:sendRequest(requestStr,callback,tb["cmd"])
end

--  装甲矩阵 背包扩容
function socketHelper:armorAddbag(callback)
    local tb={}
    tb["cmd"]="armor.addbag"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("背包扩容",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--  装甲矩阵 使用和卸下
-- line =是第几只部队（共6组）
-- id  =m9320426  使用配件或者是替换  必须line 
-- pos  =1-6   卸下一只部队pos六个位置的装甲  必须line 
function socketHelper:armorUsed(line,id,pos,callback)
    local tb={}
    tb["cmd"]="armor.used"
    tb["params"]={line=line,mid=id,pos=pos}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("使用和卸下",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--  装甲矩阵 一键装配和部队位置互换
-- line   第几部队
-- line2   更换部队之间的装甲    line 装配的和line2互换
-- armors   一键装配 ['m1212',0,0,0,0,'m432432']  共6个没有用0占位 id 对应是能装配位置的
function socketHelper:armorAssembly(line,line2,armors,callback)
    local tb={}
    tb["cmd"]="armor.assembly"
    tb["params"]={line=line,line2=line2,armors=armors}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("一键装配和部队位置互换",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--  装甲矩阵 升级
function socketHelper:armorUpgrade(id,level,callback)
    local tb={}
    tb["cmd"]="armor.upgrade"
    tb["params"]={mid=id,level=level}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--  装甲矩阵 分解（遣散）
function socketHelper:armorResolve(id,quality,callback)
    local tb={}
    tb["cmd"]="armor.resolve"
    tb["params"]={mid=id,quality=quality}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("分解",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
-------------------------------以上是装甲矩阵接口----------------------------------------------
function socketHelper:getBindDayRechargeReward(idx,callback)
    self:sendReq("active.binddayrecharge",{day=idx},callback)
end

function socketHelper:getBindTotalRechargeReward(idx,callback)
    self:sendReq("active.bindtotalrecharge",{day=idx},callback)
end

function socketHelper:armorRestricted(idx,callback)
    self:sendReq("active.armorRestricted",{index=idx},callback)
end

function socketHelper:getBindContinueRechargeReward(callback,dayIndex)
    local tb={}
    tb["cmd"]="active.bindcontinuerecharge"
    if dayIndex ~= nil then
        tb["params"]={action="getReward",day=dayIndex}
    else
        tb["params"]={action="getReward"}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("连续充值送礼",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


function socketHelper:getArmorCollectReward(index,callback)
    self:sendReq("active.armorCollect",{index=index},callback)
end

function socketHelper:getArmorUpReward(index,callback)
    self:sendReq("active.armorUp",{index=index},callback)
end

function socketHelper:acLuckyPokerSoc(free,action,aname,num,callback)
    self:sendReq("active.luckcard",{action=action,free=free,aname=aname,num=num},callback)
end

function socketHelper:acHotHeroSend(free,num,itemid,callback)
    self:sendReq("active.hothero.hothero",{itemid=itemid,free=free,num=num},callback)
end
function socketHelper:acHotHeroOpenBox(boxid,callback)
    self:sendReq("active.hothero.openBox",{boxid=boxid},callback)
end
function socketHelper:acHotHeroGetLog(callback)
    self:sendReq("active.hothero.getReportLog",{},callback)
end

--每日任务最新版领取活跃奖励
function socketHelper:dailytaskRewardPoint(tid,callback)
    print("每日任务最新版领取活跃奖励")
    self:sendReq("dailytask.reward.point",{tid=tid},callback)
end
--每日任务最新版领取任务奖励
function socketHelper:dailytaskRewardTask(tid,callback)
    print("每日任务最新版领取任务奖励")
    self:sendReq("dailytask.reward.task",{tid=tid},callback)
end


--限时精工石商店活动兑换接口
function socketHelper:seikoStoneShopBuy(propId,callback)
    local tb={}
    tb["cmd"]="active.seikoStoneShop.exchange"
    tb["params"]={itemid=propId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("限时精工石商店活动兑换道具",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日捷报列表
function socketHelper:dailynewsNewsList(callback)
    local tb={}
    tb["cmd"]="dailynews.news.list"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日捷报列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日捷报评论
function socketHelper:dailynewsNewsComment(newsId,comment,commenter,callback)
    local tb={}
    tb["cmd"]="dailynews.news.comment"
    tb["params"]={newsId=newsId,comment=comment,commenter=commenter}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日捷报评论",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日捷报点赞
function socketHelper:dailynewsNewsVote(newsId,callback)
    local tb={}
    tb["cmd"]="dailynews.news.vote"
    tb["params"]={newsId=newsId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日捷报点赞",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--每日捷报收藏
function socketHelper:mailSendnews(data,callback)
    local tb={}
    tb["cmd"]="mail.sendnews"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("每日捷报收藏",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--猎杀潜航--充值
function socketHelper:acSilentHunterReq_pay(drawNum,callback)
    self:sendReq("active.silenthunter.accuGems",{rnum=drawNum},callback)
end

--猎杀潜航--限购
function socketHelper:acSilentHunterReq_buy(callback)
    self:sendReq("active.silenthunter.limitSell",{},callback)
end

--猎杀潜航--任务详情
function socketHelper:acSilentHunterReq_taskInfo(callback)
    self:sendReq("active.silenthunter.silentHinfo",{},callback)
end

--猎杀潜航--任务领奖
function socketHelper:acSilentHunterReq_taskDraw(tk,callback)
    self:sendReq("active.silenthunter.huntertask",{tk=tk},callback)
end




--战力引导返回所需模块数据1accessory 2equip 3armor 4alien 5medal 6dockRefit
--modelTb={1,2,3,4,5,6}
function socketHelper:getDataForpowerGuide(modelTb,callback)
    self:sendReq("user.getmodel",{models=modelTb},callback)
end

--老玩家回归领奖
function socketHelper:oldPlayerBackGetReward(callback)
    self:sendReq("active.userreturn.getreward",{},callback)
end

-- 获取军团boss副本信息
function socketHelper:allianceBossGet(callback)
    local tb={}
    tb["cmd"]="achallenge.getboss"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取军团boss副本信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 攻击军团副本boss
function socketHelper:allianceBossAttack(data,callback)
   local tb={}
    tb["cmd"]="achallenge.battleboss"
    tb["params"]=data
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("攻击军团副本boss",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 一键领取军团副本军需箱 sids:普通副本id，boss副本军需箱的个数
function socketHelper:allianceRewardGetOneTime(sids,bcount,callback)
   local tb={}
    tb["cmd"]="achallenge.rewardlist"
    tb["params"]={sids=sids,bcount=bcount}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("一键领取军团副本军需箱",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--端午节制作粽子( 1甜粽子 2咸粽子)
function socketHelper:dragonBFPropMake(id,selectedNum,callback)
    self:sendReq("active.zongzizuozhan.exchange",{item=id,num=selectedNum},callback)
end

--悬赏任务--请求信息
function socketHelper:rewardtask_reqData(callback)
    self:sendReq("active.xuanshangtask.refresh",{},callback)
end

--悬赏任务--任务重置
function socketHelper:rewardtask_resettask(callback)
    self:sendReq("active.xuanshangtask.resettask",{},callback)
end

--悬赏任务--任务领奖
function socketHelper:rewardtask_getreward(idx,type,callback)
    self:sendReq("active.xuanshangtask.getreward",{tid=idx,type=type},callback)
end

--悬赏任务--商店兑换
function socketHelper:rewardtask_shop(idx,num,callback)
    self:sendReq("active.xuanshangtask.shop",{item=idx,num=num},callback)
end

--娃娃机抽奖
function socketHelper:wawaji_getreward(num,isFree,callback)
    self:sendReq("active.chaowuplan.getreward",{num=num,free=isFree},callback)
end

--娃娃机抽奖纪录
function socketHelper:wawaji_getReportLog(callback)
    self:sendReq("active.chaowuplan.getReportLog",{},callback)
end

--娃娃机分解
function socketHelper:wawaji_decompose(idTb,callback)
    self:sendReq("active.chaowuplan.decompose",{eq=idTb},callback)
end

--实名认证领奖
function socketHelper:getRealNameRegister(callback)
    self:sendReq("user.rngreward",{},callback)
end

--更改人物头像
function socketHelper:getPlayerPhoto(callback)
    self:sendReq("user.getpic",{},callback)
end


------------------------ 夺海奇兵（技巧战）------------------------

-- 夺海奇兵报名
function socketHelper:killRaceApply(callback)
    local tb={}
    tb["cmd"]="killrace.killrace.apply"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵报名",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵初始化接口
function socketHelper:killRaceInit(callback,uname)
    local tb={}
    tb["cmd"]="killrace.killrace.get"
    tb["params"]={uname=uname}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵初始化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵兵池兑换
function socketHelper:killRaceExchange(callback,fleetTb)
    local tb={}
    tb["cmd"]="killrace.killrace.exchange"
    tb["params"]={list=fleetTb}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵兵池兑换",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵匹配
function socketHelper:killRaceMarry(callback,cost)
    local tb={}
    tb["cmd"]="killrace.killrace.match"
    if cost then
        tb["params"]={cost=cost}
    else
        tb["params"]={}
    end
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵匹配",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵战斗
function socketHelper:killRaceBattle(callback,fleetinfo)
    local tb={}
    tb["cmd"]="killrace.killrace.battle"
    tb["params"]={fleetinfo=fleetinfo}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵战斗",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵奖励初始化
function socketHelper:killRaceRewardInit(callback)
    local tb={}
    tb["cmd"]="killrace.killrace.rewardFlags"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵奖励初始化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵每日奖励领取
-- item: 任务id
function socketHelper:killRaceDayRewardGet(callback,item)
    local tb={}
    tb["cmd"]="killrace.killrace.dailyReward"
    tb["params"]={item=item}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵每日奖励领取",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵段位奖励领取
-- grade: 2345对应白银,黄金,白金,王者
function socketHelper:killRaceGradeRewardGet(callback,grade)
    local tb={}
    tb["cmd"]="killrace.killrace.gradeReward"
    tb["params"]={grade=grade}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵段位奖励领取",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵赛季奖励领取
-- grade: 当前段位
function socketHelper:killRaceSeasonRewardGet(callback,grade,queue)
    local tb={}
    tb["cmd"]="killrace.killrace.seasonReward"
    tb["params"]={grade=grade,queue=queue}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵赛季奖励领取",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵商店购买
-- item: 商品id
function socketHelper:killRaceShopBuy(callback,item,grade)
    local tb={}
    tb["cmd"]="killrace.killrace.buy"
    tb["params"]={item=item,grade=grade}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵商店购买",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 夺海奇兵设置自动补兵
-- switch: 1=打开 0=关闭
function socketHelper:killRaceAutoExchange(callback,switch)
    local tb={}
    tb["cmd"]="killrace.killrace.setting"
    tb["params"]={switch=switch}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("夺海奇兵设置自动补兵",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

------------------------ 夺海奇兵（技巧战）------------------------

--塔防--开始战斗
function socketHelper:catchMouse_fight(num,free,towers,callback)
    self:sendReq("active.catchmouse.reward",{num=num,free=free,towers=towers},callback)
end

--塔防--抽奖纪录
function socketHelper:catchMouse_getLog(callback)
    self:sendReq("active.catchmouse.getReportLog",{},callback)
end

--塔防--领取捐献大奖
function socketHelper:catchMouse_getTask(callback)
    self:sendReq("active.catchmouse.tasklist",{},callback)
end

--塔防--领取任务奖励
function socketHelper:catchMouse_taskreward(p,type,callback)
    self:sendReq("active.catchmouse.taskreward",{p=p,type=type},callback)
end

--塔防--领取任务终极奖励
function socketHelper:catchMouse_taskreward_big(callback)
    self:sendReq("active.catchmouse.extrareward",{},callback)
end


--法国国庆-请求详情
function socketHelper:getLighttowerInfo(callback)
    self:sendReq("active.lighttower.towerinfo",{},callback)
end

--法国国庆-钻石完成任务
function socketHelper:getLighttowerUsegem(tid,callback)
    self:sendReq("active.lighttower.usegem",{tid=tid},callback)
end

--法国国庆-领取终极大奖
function socketHelper:getLighttowerFinalgift(callback)
    self:sendReq("active.lighttower.finalgift",{},callback)
end

--法国国庆-领取任务奖励
function socketHelper:getLighttowerTaskreward(tid,callback)
    self:sendReq("active.lighttower.taskreward",{tid=tid},callback)
end

--法国国庆-领取每层奖励
function socketHelper:getLighttowerLayerreward(layer,callback)
    self:sendReq("active.lighttower.layerreward",{layer=layer},callback)
end

--法国国庆-商店数据
function socketHelper:getLighttowerShoplist(callback)
    self:sendReq("active.lighttower.shoplist",{},callback)
end

--法国国庆-商店购买
function socketHelper:getLighttowerShopping(item,callback)
    self:sendReq("active.lighttower.shopping",{item=item},callback)
end

--法国国庆-商店充值
function socketHelper:getLighttowerDaycharge(item,callback)
    self:sendReq("active.lighttower.daycharge",{item=item},callback)
end

--配件研制_刷新
function socketHelper:pjyz_refresh(callback)
    self:sendReq("active.pjyz.refresh",{},callback)
end

--配件研发_抽奖记录
function socketHelper:pjyz_getReportLog(callback)
    self:sendReq("active.pjyz.getReportLog",{},callback)
end

--配件研制_抽奖
function socketHelper:pjyz_rand(free,item,callback)
    self:sendReq("active.pjyz.rand",{free=free,item=item},callback)
end

--配件研制_任务奖励
function socketHelper:pjyz_taskreward(tid,callback)
    self:sendReq("active.pjyz.taskreward",{tid=tid},callback)
end

--获取天梯榜信息
function socketHelper:getLadderInfo(callback)
    local tb={}
    tb["cmd"]="skyladder.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("天梯榜信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取天梯榜各个大战对阵表数据
function socketHelper:getLadderGroup(gkey,callback)
    local tb={}
    tb["cmd"]="skyladder.getgroup"
    tb["params"]={gkey=gkey}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("天梯榜对阵表信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--天梯商店兑换物品
function socketHelper:useLadderTicket(sid,callback)
    local tb={}
    tb["cmd"]="skyladder.useticket"
    tb["params"]={sid=sid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("天梯商店",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--天梯名人堂数据
function socketHelper:getLadderHistory(page,callback)
    local tb={}
    tb["cmd"]="skyladder.gethistory"
    tb["params"]={page=page}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("天梯榜名人堂数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--天梯排行榜数据action 1个人 2 军团
function socketHelper:getLadderRank(action,callback)
    local tb={}
    tb["cmd"]="skyladder.getrank"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("天梯排行榜",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--天梯积分明细数据action 1个人 2 军团
function socketHelper:getLadderLog(action,callback)
    local tb={}
    tb["cmd"]="skyladder.getlog"
    tb["params"]={action=action}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("天梯榜积分明细",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--采集物资_抽奖
function socketHelper:collect_getreward(free,num,callback)
    self:sendReq("active.collect.getreward",{free=free,num=num},callback)
end

--采集物资_记录
function socketHelper:collect_getReportLogd(callback)
    self:sendReq("active.collect.getReportLog",{},callback)
end

--采集物资_积分兑换商店
function socketHelper:collect_shopping(item,num,callback)
    self:sendReq("active.collect.shopping",{item=item,num=num},callback)
end

--采集物资_刷新
function socketHelper:collect_refresh(callback)
    self:sendReq("active.collect.refresh",{},callback)
end



--配件批量强化
-- type    string  配件所属坦克类型
-- ptype   int 装备的位置
-- count   int 强化次数
-- use json    使用道具
-- aid string  配件的id(背包中)
function socketHelper:accessoryBatchupgrade(tankID,partID,aID,amuletNum,count,callback)
    local tb={}
    tb["cmd"]="accessory.batchupgrade"
    if(tankID~=nil)then
        tb["params"]={type=tankID,ptype=partID}
    else
        tb["params"]={aid=aID}
    end
    if amuletNum and type(amuletNum)=="table" then
        tb["params"]["use"]=amuletNum
    end
    tb["params"]["count"]=count or 1
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("配件批量强化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--使用红包道具发红包 pid 道具ID num 使用道具数量  selectChannel 玩家选择的频道
function socketHelper:useRedGiftProp(pid,num,selectChannel,callback)
    local tb={}
    tb["cmd"]="user.redenvelope.send"
    tb["params"]={pid = pid,num=num,channel=selectChannel}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("使用红包道具发红包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取玩家发送的红包的详细信息
function socketHelper:getRedGiftInformation(redid,callback)
    local tb={}
    tb["cmd"]="user.redenvelope.getredinfo"
    tb["params"]={redid=redid} -- id 红包id
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取红包详细信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取某频道所有的红包
function socketHelper:getRedGiftsByChannel(channel, callback)
    local tb={}
    tb["cmd"]="user.redenvelope.getbychannel"
    tb["params"]={channel=channel} -- channel 频道  1 世界 2 军团 nil 全部
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取某频道所有的红包",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--将领大选_刷新
function socketHelper:heroelection_refresh(callback)
    self:sendReq("active.heroelection.refresh",{},callback)
end

--将领大选_抽奖记录
function socketHelper:heroelection_getReportLog(callback)
    self:sendReq("active.heroelection.getReportLog",{},callback)
end

--将领大选_抽奖
function socketHelper:heroelection_elect(hindex,item,free,callback)
    self:sendReq("active.heroelection.elect",{hindex=hindex,item=item,free=free},callback)
end

--将领大选_获取材料，分解
--"act": 执行类型 1预览 2执行重生方法
--"type": 消耗物品类型1道具 2钻石
function socketHelper:heroelection_rebirth(hid,act,type,callback)
    self:sendReq("active.heroelection.rebirth",{hid=hid,act=act,type=type},callback)
end

function socketHelper:hero_rebirt(hid,act,type,callback,key)
    self:sendReq("hero.rebirth",{hid=hid,act=act,type=type,aname=key},callback)
end

--异星任务_列表
function socketHelper:heroelection_tasklist(callback)
    self:sendReq("active.alientask.tasklist",{},callback)
end

--异星任务_任务奖励
function socketHelper:heroelection_taskreward(p,type,callback)
    self:sendReq("active.alientask.taskreward",{type=type,p=p},callback)
end

--异星任务_额外奖励
function socketHelper:heroelection_extrareward(callback)
    self:sendReq("active.alientask.extrareward",{},callback)
end



--异星营地_刷新
function socketHelper:aliencampsite_pillagerefresh(callback)
    self:sendReq("active.aliencampsite.pillagerefresh",{},callback)
end

--异星营地_抽奖
function socketHelper:aliencampsite_pillage(free,num,callback)
    self:sendReq("active.aliencampsite.pillage",{free=free,num=num},callback)
end

--异星营地记录
function socketHelper:aliencampsite_pillagelog(callback)
    self:sendReq("active.aliencampsite.pillagelog",{},callback)
end

--异星营地任务领奖
function socketHelper:aliencampsite_campsitetask(tid,callback)
    self:sendReq("active.aliencampsite.campsitetask",{tid=tid},callback)
end


--船坞监工_抽奖
function socketHelper:docksupervisor_drawreward(num,free,callback)
    self:sendReq("active.docksupervisor.drawreward",{free=free,num=num},callback)
end

--船坞监工_抽奖记录
function socketHelper:docksupervisor_getReportLog(callback)
    self:sendReq("active.docksupervisor.getReportLog",{},callback)
end

--船坞监工_购买碎片
function socketHelper:docksupervisor_buyfragment(fragmentid,num,callback)
    self:sendReq("active.docksupervisor.buyfragment",{fragmentid=fragmentid,num=num},callback)
end

--船坞监工_合成舰船
function socketHelper:docksupervisor_composeship(callback)
    self:sendReq("active.docksupervisor.composeship",{},callback)
end

--船坞监工_改造舰船
function socketHelper:docksupervisor_shipupgrade(num,aid,callback)
    self:sendReq("active.docksupervisor.shipupgrade",{aid=aid,num=num},callback)
end

--狂欢日_刷新
function socketHelper:orgiasticday_shoplist(callback)
    self:sendReq("active.orgiasticday.shoplist",{},callback)
end

--狂欢日_购买1
function socketHelper:orgiasticday_grab(itemid,callback)
    self:sendReq("active.orgiasticday.grab",{itemid=itemid},callback)
end

--狂欢日_购买2
function socketHelper:orgiasticday_buy(itemid,callback)
    self:sendReq("active.orgiasticday.buy",{itemid=itemid},callback)
end

--德国领取绑定邮箱奖励
function socketHelper:movga_drawBindEmailAward(callback)
    self:sendReq("user.bindmail",{},callback)
end
--啤酒节_每日充值奖励
function socketHelper:beerfestival_getChargeReward(callback)
    self:sendReq("active.beerfestival.getChargeReward",{},callback)
end

--啤酒节_facebook分享奖励
function socketHelper:beerfestival_fbreward(callback)
    self:sendReq("active.beerfestival.fbreward",{},callback)
end

--啤酒节_阶段奖励
function socketHelper:beerfestival_stagereward(stage,item,callback)
    self:sendReq("active.beerfestival.stagereward",{stage=stage,item=item},callback)
end

--啤酒节_获取信息
function socketHelper:beerfestival_cupinfo(callback)
    self:sendReq("active.beerfestival.cupinfo",{},callback)
end

--啤酒节_最终大奖
function socketHelper:beerfestival_finalgift(callback)
    self:sendReq("active.beerfestival.finalgift",{},callback)
end

--啤酒节_捐献材料
function socketHelper:beerfestival_contribute(item,num,callback)
    self:sendReq("active.beerfestival.contribute",{item=item,num=num},callback)
end

--啤酒节_facebook链接
function socketHelper:beerfestival_fbURL(callback)
    self:sendReq("active.beerfestival.fbURL",{},callback)
end

--国庆礼花_记录
function socketHelper:gqlh_getReportLog(callback)
    self:sendReq("active.gqlh.getReportLog",{},callback)
end

--军团分享_礼包领取
function socketHelper:allianceshare_getreward(id,callback)
    self:sendReq("active.allianceshare.getreward",{id=id},callback)
end

--军团分享_礼包列表
function socketHelper:allianceshare_glist(callback)
    self:sendReq("active.allianceshare.glist",{},callback)
end

--军团分享_档位列表
function socketHelper:allianceshare_clist(callback)
    self:sendReq("active.allianceshare.clist",{},callback)
end

--军团分享_领取奖励
function socketHelper:allianceshare_creward(item,callback)
    self:sendReq("active.allianceshare.creward",{item=item},callback)
end

--军团分享_查看礼包
function socketHelper:allianceshare_view(id,callback)
    self:sendReq("active.allianceshare.view",{id=id},callback)
end

--军团分享_未领取奖励
function socketHelper:allianceshare_canreceive(callback)
    self:sendReq("active.allianceshare.canreceive",{},callback)
end

--狙击海盗_记录
function socketHelper:jjhd_getReportLog(callback)
    self:sendReq("active.jjhd.getReportLog",{},callback)
end

--狙击海盗_抽奖
function socketHelper:jjhd_lottery(num,free,callback)
    self:sendReq("active.jjhd.lottery",{free=free,num=num},callback)
end

--国庆礼花_兑换
function socketHelper:gqlh_shopping(item,num,callback)
    self:sendReq("active.gqlh.shopping",{item=item,num=num},callback)
end

--国庆礼花_礼花
function socketHelper:gqlh_fireworks(num,free,callback)
    self:sendReq("active.gqlh.fireworks",{num=num,free=free},callback)
end

--国庆礼花_刷新
function socketHelper:gqlh_refresh(callback)
    self:sendReq("active.gqlh.refresh",{},callback)
end

--国庆礼花_全服奖励
function socketHelper:gqlh_reward(item,callback)
    self:sendReq("active.gqlh.reward",{item=item},callback)
end
--武器研发_记录
function socketHelper:wqyf_getReportLog(callback)
    self:sendReq("active.wqyf.getReportLog",{},callback)
end

--武器研发_抽奖
function socketHelper:wqyf_lottery(free,num,callback)
    self:sendReq("active.wqyf.lottery",{free=free,num=num},callback)
end

--武器研发_刷新
function socketHelper:wqyf_refresh(callback)
    self:sendReq("active.wqyf.refresh",{},callback)
end

--武器研发_充值奖励
function socketHelper:wqyf_creward(callback)
    self:sendReq("active.wqyf.creward",{},callback)
end

--武器研发_兑换碎片
function socketHelper:wqyf_exchange(num,callback)
    self:sendReq("active.wqyf.exchange",{num=num},callback)
end

--狙击海盗_兑换
function socketHelper:jjhd_shopping(item,num,callback)
    self:sendReq("active.jjhd.shopping",{item=item,num=num},callback)
end

--狙击海盗_刷新
function socketHelper:jjhd_refresh(callback)
    self:sendReq("active.jjhd.refresh",{},callback)
end
--橙配馈赠_充值奖励
function socketHelper:cpkz_creward(item,callback)
    self:sendReq("active.cpkz.creward",{item=item},callback)
end

--橙配馈赠_购买
function socketHelper:cpkz_shop(item,useNum,callback)
    self:sendReq("active.cpkz.shop",{item=item,useNum=useNum},callback)
end

--橙配馈赠_刷新
function socketHelper:cpkz_refresh(callback)
    self:sendReq("active.cpkz.refresh",{},callback)
end
--批量使用统率书
function socketHelper:user_multitroopsup(callback)
    self:sendReq("user.multitroopsup",{},callback)
end

--二周年_刷新
function socketHelper:anniversary2_refresh(callback)
    self:sendReq("active.anniversary2.refresh",{},callback)
end

--二周年_日记奖励
function socketHelper:anniversary2_careerreward(item,callback)
    self:sendReq("active.anniversary2.careerreward",{item=item},callback)
end

--二周年_连续充值奖励
function socketHelper:anniversary2_lxreward(callback)
    self:sendReq("active.anniversary2.lxreward",{},callback)
end

--二周年_单笔充值
function socketHelper:anniversary2_sigreward(callback)
    self:sendReq("active.anniversary2.sigreward",{},callback)
end

--二周年_累计充值
function socketHelper:anniversary2_chargereward(callback)
    self:sendReq("active.anniversary2.chargereward",{},callback)
end

--二周年_使用蓝卡
function socketHelper:anniversary2_usebluecard(callback)
    self:sendReq("active.anniversary2.usebluecard",{},callback)
end

--二周年_应援
function socketHelper:anniversary2_support(callback)
    self:sendReq("active.anniversary2.support",{},callback)
end

--二周年_全服应援奖励
function socketHelper:anniversary2_spreward(item,callback)
    self:sendReq("active.anniversary2.spreward",{item=item},callback)
end

--二周年_facebook分享奖励
function socketHelper:anniversary2_fbreward(callback)
    self:sendReq("active.anniversary2.fbreward",{},callback)
end

--二周年_分享红卡
function socketHelper:anniversary2_share(callback)
    self:sendReq("active.anniversary2.share",{},callback)
end

--二周年_查看分享红卡
function socketHelper:anniversary2_view(id,callback)
    self:sendReq("active.anniversary2.view",{id=id},callback)
end
 
--二周年_领取分享红卡
function socketHelper:anniversary2_grab(id,callback)
    self:sendReq("active.anniversary2.grab",{id=id},callback)
end

--二周年_回归充值奖励
function socketHelper:anniversary2_returncharge(callback)
    self:sendReq("active.anniversary2.returncharge",{},callback)
end
--二周年_召回奖励
function socketHelper:anniversary2_backreward(callback)
    self:sendReq("active.anniversary2.backreward",{},callback)
end
--二周年_回归奖励
function socketHelper:anniversary2_returnreward(callback)
    self:sendReq("active.anniversary2.returnreward",{},callback)
end

--二周年_facebook链接
function socketHelper:anniversary2_fbURL(callback)
    self:sendReq("active.anniversary2.fbURL",{},callback)
end

--二周年_绑定玩家
function socketHelper:anniversary2_bind(inviteCode,callback)
    self:sendReq("active.anniversary2.bind",{inviteCode=inviteCode},callback)
end
-- 军团领地选址
function socketHelper:allianceDomainBaseCreate(callback,x,y,aid,cost)
    self:sendReq("territory.set.create",{target={x,y},aid=aid,buildCost=cost},callback)
end

-- 军团领地搬家
function socketHelper:allianceDomainBaseChange(callback,x,y,aid,cost)
    self:sendReq("territory.set.move",{target={x,y},aid=aid,buildCost=cost},callback)
end

-- 军团领地恢复
-- costType:  1=消耗钻石  2=消耗资金
-- buildCost: 炸矿需要的军团资金
function socketHelper:allianceDomainBaseRecovery(callback,x,y,aid,buildCost,costType,recoveryCost)
    self:sendReq("territory.set.recovery",{target={x,y},aid=aid,buildCost=buildCost,costType=costType,recoveryCost=recoveryCost},callback)
end

-- 军团领地小地图
function socketHelper:allianceDomainMiniMap(callback,startIdx,endIdx,seaFlag)
    self:sendReq("territory.set.minimap",{sIdx=startIdx,eIdx=endIdx,seaFlag=seaFlag},callback)
end

--公海领地数据初始化(memberNeed 是否需要同时拉个人相关数据)
function socketHelper:allianceDomainInit(allianceId,memberNeed,callback)
    local tb={}
    tb["cmd"]="territory.getinfo"
    tb["params"]={aid=allianceId,m = memberNeed}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地数据初始化",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--公海领地初始化成员信息
function socketHelper:allianceDomainInitMember(callback)
    local tb={}
    tb["cmd"]="territory.get.member"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地初始化成员信息",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地发展值补满
function socketHelper:allianceDomainFillUpDevelop(callback)
    local tb={}
    tb["cmd"]="allianceDomain.buildUpgrade"
    tb["params"]={id=id}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地发展值补满",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地获取捕获海盗军团列表数据
function socketHelper:allianceDomainRebelGet(allianceId,callback)
    local tb={}
    tb["cmd"]="territory.get.acrank"
    tb["params"]={aid=allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地获取捕获海盗军团列表数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地获取捕获海盗个人列表数据
function socketHelper:allianceDomainRebelPersonGet(callback)
    local tb={}
    tb["cmd"]="territory.get.personalrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地获取捕获海盗个人列表数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地获取捕获海盗领奖
function socketHelper:allianceDomainRebelRewardGet(callback)
    local tb={}
    tb["cmd"]="territory.get.rankreward"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地获取捕获海盗领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地建筑升级（buildId 建筑id）
function socketHelper:allianceDomainBuildUpgrade(allianceId,buildId,callback)
    local tb={}
    tb["cmd"]="territory.upgrade"
    tb["params"]={aid=allianceId,bid=buildId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地建筑升级",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地建筑升级取消（buildId 建筑id）
function socketHelper:allianceDomainCancelUpgrade(allianceId,buildId,callback)
    local tb={}
    tb["cmd"]="territory.cancel"
    tb["params"]={aid=allianceId,bid=buildId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地建筑升级取消",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地资源分配（memberId 成员id）
function socketHelper:allianceDomainAllotResource(aid,memberId,resource,callback)
    local tb={}
    tb["cmd"]="territory.set.allotRes"
    tb["params"]={aid=aid,member=memberId,resource=resource}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地资源分配",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 公海领地资源分配选人列表
function socketHelper:allianceDomainAllotList(callback,aid)
    self:sendReq("territory.set.allottedList",{aid=aid},callback)
end

-- --公海领地资源采集
-- function socketHelper:allianceDomainCollectResource(callback)
--     local tb={}
--     tb["cmd"]="allianceDomain.buildUpgrade"
--     tb["params"]={id=id}
--     self:addBaseInfo(tb)
--     local requestStr=G_Json.encode(tb)
--     print("公海领地资源采集",requestStr)
--     self:sendRequest(requestStr,callback,tb["cmd"])
-- end


--公海领地矿点刷新
function socketHelper:allianceDomainRefreshResource(allianceId,callback)
    local tb={}
    tb["cmd"]="territory.randmine"
    tb["params"]={aid=allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地矿点刷新",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地矿点刷新确定
function socketHelper:allianceDomainRefreshResourceSure(callback)
    local tb={}
    tb["cmd"]="territory.set.setmine"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地矿点刷新确定",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--公海领地初始化任务
function socketHelper:allianceDomainTaskGet(callback)
    local tb={}
    tb["cmd"]="territory.get.task"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地初始化任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--公海领地查看军团任务每个成员的完成量
function socketHelper:allianceDomainTaskView(callback)
    local tb={}
    tb["cmd"]="territory.get.atcontrilist"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地查看军团任务每个成员的完成量",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地获得可发布的军团任务
function socketHelper:allianceDomainReleaseTaskGet(callback)
    local tb={}
    tb["cmd"]="territory.get.publist"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地获得可发布的军团任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地发布新军团任务
function socketHelper:allianceDomainReleaseTask(taskId,allianceId,callback)
    local tb={}
    tb["cmd"]="territory.set.pubtask"
    tb["params"]={tid=taskId,aid=allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地发布新军团任务",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end


--公海领地刷新可发布军团任务列表
function socketHelper:allianceDomainRefreshTask(allianceId,callback)
    local tb={}
    tb["cmd"]="territory.set.rftask"
    tb["params"]={aid=allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地刷新可发布军团任务列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地领取任务奖励
function socketHelper:allianceDomainGetTaskReward(taskId,tType,allianceId,callback)
    local tb={}
    tb["cmd"]="territory.get.taskreward"
    tb["params"]={tid=taskId,tp=tType,aid=allianceId}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地领取任务奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地密码破译isFree--非免费 1免费
function socketHelper:allianceDomainCrack(allianceId,isFree,callback)
    local tb={}
    tb["cmd"]="territory.crack"
    tb["params"]={aid=allianceId,free=isFree}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地密码破译",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--公海领地排行列表
function socketHelper:allianceDomainListGet(callback)
    local tb={}
    tb["cmd"]="territory.get.territoryrank"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("公海领地排行列表",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团领地购买发展值
function socketHelper:allianceDomainBuyDevelop(callback,aid,costType,costValue)
    self:sendReq("territory.set.buyDevPoint",{aid=aid,recoveryCost=costValue,costType=costType},callback)
end

--击破壁垒_刷新
function socketHelper:jpbl_refresh(callback)
    self:sendReq("active.jpbl.refresh",{},callback)
end

--击破壁垒_抽奖
function socketHelper:jpbl_lottery(callback)
    self:sendReq("active.jpbl.lottery",{},callback)
end

--万圣节狂欢_刷新
function socketHelper:wsjkh_refresh(callback)
    self:sendReq("active.wsjkh.refresh",{},callback)
end

--万圣节狂欢_购买礼包
function socketHelper:wsjkh_buygift(callback, num)
    self:sendReq("active.wsjkh.buygift",{num=num},callback)
end

--万圣节狂欢_充值礼包
function socketHelper:wsjkh_chargereward(callback)
    self:sendReq("active.wsjkh.chargereward",{},callback)
end

--万圣节狂欢_军团积分排行
function socketHelper:wsjkh_getRank(callback)
    self:sendReq("active.wsjkh.getRank",{},callback)
end

--万圣节狂欢_南瓜头奖励
function socketHelper:wsjkh_scoreReward(item,callback)
    self:sendReq("active.wsjkh.scoreReward",{item=item},callback)
end

--万圣节狂欢_成员积分排行
function socketHelper:wsjkh_memrank(callback)
    self:sendReq("active.wsjkh.memrank",{},callback)
end

--万圣节狂欢_填充南瓜
function socketHelper:wsjkh_fill(wsjkh_a1,wsjkh_a2,wsjkh_a3,wsjkh_a4,callback)
    self:sendReq("active.wsjkh.fill",{wsjkh_a1=wsjkh_a1,wsjkh_a2=wsjkh_a2,wsjkh_a3=wsjkh_a3,wsjkh_a4=wsjkh_a4},callback)
end

--万圣节狂欢_facebook地址
function socketHelper:wsjkh_fbURL(callback)
    self:sendReq("active.wsjkh.fbURL",{},callback)
end

--万圣节狂欢_facebook分享奖励
function socketHelper:wsjkh_fbreward(callback)
    self:sendReq("active.wsjkh.fbreward",{},callback)
end

--万圣节狂欢_军团积分领奖
function socketHelper:wsjkh_rankReward(rank,callback)
    self:sendReq("active.wsjkh.rankReward",{rank=rank},callback)
end

--感恩节_初始化玩家数据
function socketHelper:thanksgiving_init(callback)
    self:sendReq("active.thanksgiving.init",{},callback)
end

--感恩节_领取宝箱
function socketHelper:thanksgiving_gift(callback,index)
    self:sendReq("active.thanksgiving.gift",{index=index},callback)
end

--感恩节_兑换
function socketHelper:thanksgiving_exchange(callback,item,num)
    self:sendReq("active.thanksgiving.exchange",{item=item,num=num},callback)
end

--感恩节_充值领奖
function socketHelper:thanksgiving_pay(callback,recharge,num)
    self:sendReq("active.thanksgiving.chargegift",{recharge=recharge,num=num},callback)
end

--战舰梦工厂_改造船
function socketHelper:zjmgc_shipremake(aid,num,callback)
    self:sendReq("active.zjmgc.shipremake",{aid=aid,num=num},callback)
end

--战舰梦工厂_刷新
function socketHelper:zjmgc_refresh(callback)
    self:sendReq("active.zjmgc.refresh",{},callback)
end

--战舰梦工厂_记录
function socketHelper:zjmgc_getReportLog(callback)
    self:sendReq("active.zjmgc.getReportLog",{},callback)
end

--战舰梦工厂_激活船体
function socketHelper:zjmgc_lottery(free,num,callback)
    self:sendReq("active.zjmgc.lottery",{free=free,num=num},callback)
end

--扫雷_初始化
function socketHelper:demining_init(callback)
    self:sendReq("active.demining.init",{},callback)
end

--扫雷_抽奖
function socketHelper:demining_lottery(free,num,callback)
    self:sendReq("active.demining.cost",{free=free,num=num},callback)
end

--扫雷_扫
function socketHelper:demining_gamestart(index,callback)
    self:sendReq("active.demining.gamestart",{index=index},callback)
end

--扫雷_历史记录
function socketHelper:demining_getReportLog(callback)
    self:sendReq("active.demining.record",{},callback)
end

--扫雷_任务
function socketHelper:demining_task(index,callback)
    self:sendReq("active.demining.task",{index=index},callback)
end
--鬼牌_初始化数据
function socketHelper:ghost_init(callback)
    self:sendReq("active.ghost.init",{},callback)
end

--扫雷_抽奖记录
function socketHelper:ghost_record(callback)
    self:sendReq("active.ghost.record",{},callback)
end

--鬼牌_抽奖
function socketHelper:ghost_cost(free,num,callback)
    self:sendReq("active.ghost.cost",{free=free,num=num},callback)
end

--鬼牌_任务
function socketHelper:ghost_task(index,callback)
    self:sendReq("active.ghost.task",{index=index},callback)
end

--鬼牌_翻牌
function socketHelper:ghost_gamestart(index,callback)
    self:sendReq("active.ghost.gamestart",{index=index},callback)
end

--鬼牌_停止翻牌
function socketHelper:ghost_stop(callback)
    self:sendReq("active.ghost.stop",{},callback)
end





-- 异星武器宝石 初始化
function socketHelper:alienStoneInit(callback)
    self:sendReq("alienweapon.jewel.initjewel",{},callback)
end

-- 异星武器宝石 镶嵌
function socketHelper:alienStoneEquip(callback,wID,jId)
    self:sendReq("alienweapon.jewel.set",{w=wID,j=jId},callback)
end

-- 异星武器宝石 卸下（取消镶嵌）
function socketHelper:alienStoneEquipCancle(callback,wID,jId)
    self:sendReq("alienweapon.jewel.demount",{w=wID,j=jId},callback)
end

-- 异星武器宝石商店 初始化
function socketHelper:alienStoneShopInit(callback)
    self:sendReq("alienweapon.jewel.initshop",{},callback)
end

-- 异星武器宝石 合成
function socketHelper:alienStoneCompose(callback,stoneId,useProp,useGems,method)
    self:sendReq("alienweapon.jewel.compose",{j=stoneId,usep=useProp,useg=useGems,method=method},callback)
end

-- 异星武器宝石 洗练
function socketHelper:alienStoneWash(callback,stoneId)
    self:sendReq("alienweapon.jewel.succinct",{j=stoneId},callback)
end

-- 异星武器宝石 洗练保存
function socketHelper:alienStoneWashSave(callback,stoneId,key,value)
    self:sendReq("alienweapon.jewel.saveSuccinct",{j=stoneId,s=key,v=value},callback)
end

-- 异星武器宝石 商店购买
function socketHelper:alienStoneShopBuy(callback,itemId,num,bType,price)
    self:sendReq("alienweapon.jewel.exchange",{item=itemId,num=num,type=bType,price=price},callback)
end

-- 异星武器宝石 一键镶嵌
function socketHelper:alienStoneEquipOneKey(callback,wID)
    self:sendReq("alienweapon.jewel.easyset",{w=wID},callback)
end

-- 异星武器宝石 一键镶嵌
function socketHelper:alienStoneTakeOffOneKey(callback,wID)
    self:sendReq("alienweapon.jewel.easydemount",{w=wID},callback)
end

-- 异星武器宝石 一键合成
function socketHelper:alienStoneComposeOneKey(callback,method,select,useProp,useGems)
    self:sendReq("alienweapon.jewel.easycompose",{method=method,se=select,usep=useProp,useg=useGems},callback)
end

-- 异星武器宝石 宝石分解
function socketHelper:alienStoneSaleStone(callback,stone)
    self:sendReq("alienweapon.jewel.resolve",{j=stone},callback)
end

--德国七日狂欢_刷新
function socketHelper:sevendays_refresh(callback)
    self:sendReq("active.sevendays.refresh",{},callback)
end

--德国七日狂欢_任务奖励
function socketHelper:sevendays_taskreward(d,tid,callback)
    self:sendReq("active.sevendays.taskreward",{d=d,tid=tid},callback)
end
--装扮圣诞树_兑换
function socketHelper:dresstree_exchange(id,n,callback)
    self:sendReq("active.dresstree.exchange",{id=id,n=n},callback)
end

--装扮圣诞树_点亮树奖励
function socketHelper:dresstree_gift(id,callback)
    self:sendReq("active.dresstree.gift",{id=id},callback)
end

--装扮圣诞树_单笔充值
function socketHelper:dresstree_single(callback)
    self:sendReq("active.dresstree.single",{},callback)
end

--装扮圣诞树_累计充值
function socketHelper:dresstree_charge(callback)
    self:sendReq("active.dresstree.charge",{},callback)
end

--装扮圣诞树_装扮
function socketHelper:dresstree_lottery(id,callback)
    self:sendReq("active.dresstree.lottery",{id=id},callback)
end

--装扮圣诞树_刷新
function socketHelper:dresstree_refresh(callback)
    self:sendReq("active.dresstree.refresh",{},callback)
end

--装扮圣诞树_facebook分享奖励
function socketHelper:dresstree_fbURL(callback)
    self:sendReq("active.dresstree.fbURL",{},callback)
end

--装扮圣诞树_分享奖励
function socketHelper:dresstree_fbreward(callback)
    self:sendReq("active.dresstree.fbreward",{},callback)
end

--跨年福袋_刷新
function socketHelper:luckybag_refresh(callback)
    self:sendReq("active.luckybag.refresh",{},callback)
end

--跨年福袋_任务奖励
function socketHelper:luckybag_task(id,callback)
    self:sendReq("active.luckybag.task",{id=id},callback)
end

--跨年福袋_抽奖
function socketHelper:luckybag_lottery(pid,callback)
    self:sendReq("active.luckybag.lottery",{pid=pid},callback)
end


--圣诞雪人_刷新
function socketHelper:snowman_refresh(callback)
    self:sendReq("active.snowman.refresh",{},callback)
end

--圣诞雪人_记录
function socketHelper:snowman_getReportLog(callback)
    self:sendReq("active.snowman.getReportLog",{},callback)
end

--圣诞雪人_抽奖
function socketHelper:snowman_lottery(free,num,callback)
    self:sendReq("active.snowman.lottery",{free=free,num=num},callback)
end

--圣诞雪人_领取积分奖励
function socketHelper:snowman_gift(index,callback)
    self:sendReq("active.snowman.gift",{index=index},callback)
end

--圣诞雪人_商店
function socketHelper:snowman_shopping(item,num,callback)
    self:sendReq("active.snowman.shopping",{item=item,num=num},callback)
end

function socketHelper:getVersionUpdateReward(version,callback)
    local tb={}
    tb["cmd"]="user.gameversion"
    tb["params"]={version=version}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("领取客户端版本更新的奖励",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end
--跨年福袋_抽奖记录
function socketHelper:luckybag_getReportLog(callback)
    self:sendReq("active.luckybag.getReportLog",{},callback)
end

--矩阵商店_刷新
function socketHelper:armorshop_refresh(callback)
    self:sendReq("active.armorshop.refresh",{},callback)
end

--矩阵商店_购买
function socketHelper:armorshop_buy(shop,id,usezk,callback)
    self:sendReq("active.armorshop.buy",{shop=shop,id=id,usezk=usezk},callback)
end

--3k领取绑定手机奖励
function socketHelper:drawBindPhoneAward(callback)
    self:sendReq("user.bindphone",{},callback)
end

--岁末回馈_刷新
function socketHelper:feedback_refresh(callback)
    self:sendReq("active.feedback.refresh",{},callback)
end

--岁末回馈_领奖
function socketHelper:feedback_gift(id,tid,callback)
    self:sendReq("active.feedback.gift",{id=id,tid=tid},callback)
end
--连续消费_刷新
function socketHelper:lxxf_refresh(callback)
    self:sendReq("active.lxxf.refresh",{},callback)
end

--连续消费_领奖
function socketHelper:lxxf_gift(id,callback)
    self:sendReq("active.lxxf.gift",{id=id},callback)
end

--连续消费_单日补签
function socketHelper:lxxf_single(id,callback)
    self:sendReq("active.lxxf.single",{id=id},callback)
end

--连续消费_全部补签
function socketHelper:lxxf_all(callback)
    self:sendReq("active.lxxf.all",{},callback)
end
--红包回馈_刷新
function socketHelper:redbagback_refresh(callback)
    self:sendReq("active.redbagback.refresh",{},callback)
end

--红包回馈_领奖
function socketHelper:redbagback_reward(item,id,callback)
    self:sendReq("active.redbagback.reward",{item=item,id=id},callback)
end

--异星科技重置
function socketHelper:alienTechReset(selectIndex,tankIndex,callback)
    self:sendReq("alien.reset.resettech",{tree=selectIndex,id=tankIndex},callback)
end

--合服大战_刷新
function socketHelper:hfdz_refresh(callback)
    self:sendReq("active.hfdz.refresh",{},callback)
end

--合服大战_刷新2
function socketHelper:hfdz_refresh2(callback)
    self:sendReq("active.hfdz.getRank",{},callback)
end

--合服大战_任务奖励
function socketHelper:hfdz_task(tid,callback)
    self:sendReq("active.hfdz.task",{tid=tid},callback)
end

--合服大战_购买礼包
function socketHelper:hfdz_buy(callback)
    self:sendReq("active.hfdz.buy",{},callback)
end

--合服大战_排行榜奖励
function socketHelper:hfdz_rankReward(rank,callback)
    self:sendReq("active.hfdz.rankReward",{rank=rank},callback)
end

--合服大战__积分奖励
function socketHelper:hfdz_scorereward(callback)
    self:sendReq("active.hfdz.scorereward",{},callback)
end

--新技能系统勋章兑换
--param pid: 要兑换的道具ID
function socketHelper:skillGetProp(pid,callback)
    self:sendReq("skill.change",{pid=pid},callback)
    -- print("新技能系统勋章兑换")
end
--海底勘探_刷新
function socketHelper:seadrill_refresh(callback)
    self:sendReq("active.seadrill.refresh",{},callback)
end

--海底勘探_抽奖
function socketHelper:seadrill_lottery(free,num,callback)
    self:sendReq("active.seadrill.lottery",{free=free,num=num},callback)
end

--海底勘探_抽奖记录
function socketHelper:seadrill_getReportLog(callback)
    self:sendReq("active.seadrill.getReportLog",{},callback)
end

--海底勘探_任务奖励
function socketHelper:seadrill_task(tid,callback)
    self:sendReq("active.seadrill.task",{tid=tid},callback)
end

--欢天转转乐_刷新
function socketHelper:happyday_refresh(callback)
    self:sendReq("active.happyday.refresh",{},callback)
end

--欢天转转乐_商店兑换
function socketHelper:happyday_shopping(item,num,callback)
    self:sendReq("active.happyday.shopping",{item=item,num=num},callback)
end

--欢天转转乐_抽奖
function socketHelper:happyday_lottery(free,num,callback)
    self:sendReq("active.happyday.lottery",{free=free,num=num},callback)
end

--欢天转转乐_记录
function socketHelper:happyday_getReportLog(callback)
    self:sendReq("active.happyday.getReportLog",{},callback)

end
--将心补心_刷新
function socketHelper:heart_refresh(callback)
    self:sendReq("active.heart.refresh",{},callback)
end

--将心补心_抽奖
function socketHelper:heart_lottery(free,num,callback)
    self:sendReq("active.heart.lottery",{free=free,num=num},callback)
end

--将心补心_记录
function socketHelper:heart_getReportLog(callback)
    self:sendReq("active.heart.getReportLog",{},callback)
end

--将心补心_领奖
function socketHelper:heart_gift(callback)
    self:sendReq("active.heart.gift",{},callback)
end
--德国月卡_刷新
function socketHelper:germancard_refresh(callback)
    self:sendReq("active.germancard.refresh",{},callback)
end

--德国月卡_开启领奖
function socketHelper:germancard_open(item,callback)
    self:sendReq("active.germancard.open",{item=item},callback)
end

--德国月卡_领奖
function socketHelper:germancard_reward(item,callback)
    self:sendReq("active.germancard.reward",{item=item},callback)
end


--勋章兑换_刷新
function socketHelper:medal_refresh(callback)
    self:sendReq("active.medal.refresh",{},callback)
end

--勋章兑换_兑换
function socketHelper:medal_exchange(item,num,callback)
    self:sendReq("active.medal.exchange",{item=item,num=num},callback)
end

--集中训练_刷新
function socketHelper:jzxl_refresh(callback)
    self:sendReq("active.jzxl.refresh",{},callback)
end

--集中训练_抽奖
function socketHelper:jzxl_lottery(num,free,t,callback)
    self:sendReq("active.jzxl.lottery",{num=num,free=free,t=t},callback)
end

--集中训练_记录
function socketHelper:jzxl_getReportLog(callback)
    self:sendReq("active.jzxl.getReportLog",{},callback)
end

--集中训练_任务奖励
function socketHelper:jzxl_task(tid,callback)
    self:sendReq("active.jzxl.task",{tid=tid},callback)
end



--表彰大会_刷新
function socketHelper:bzdh_refresh(callback)
    self:sendReq("active.bzdh.refresh",{},callback)
end

--表彰大会_记录
function socketHelper:bzdh_getReportLog(callback)
    self:sendReq("active.bzdh.getReportLog",{},callback)
end

--表彰大会_抽奖
function socketHelper:bzdh_lottery(free,num,callback)
    self:sendReq("active.bzdh.lottery",{free=free,num=num},callback)
end

--表彰大会_将领重生
function socketHelper:bzdh_rebirth(hid,act,type,callback)
    self:sendReq("active.bzdh.rebirth",{hid=hid,act=act,type=type},callback)
end

-- 海域争夺战队列加速
function socketHelper:cronAttackSpeedUpForDomain(callback,cronid,pid)
    self:sendReq("territory.seawar.speedUp",{cronid=cronid,pid=pid},callback)
end

-- 海域争夺战队列返回
function socketHelper:cronAttackBackForDomain(callback,cronid,target)
    self:sendReq("territory.seawar.back",{cronid=cronid,target=target},callback)
end

-- 海域争夺战 侦查
function socketHelper:scoutForDomain(callback,land,costGems)
    self:sendReq("territory.seawar.scout",{land=land,cost=costGems},callback)
end

-- 海域争夺战 驻防部队
function socketHelper:defenderListForDomain(callback,bid)
    self:sendReq("territory.seawar.defenderList",{bid=bid},callback)
end

-- 海域争夺战 敌军来袭列表
function socketHelper:enemyListForDomain(callback,aid,bid)
    self:sendReq("territory.seawar.alertList",{aid=aid,bid=bid},callback)
end

-- 海域争夺战 军团排行榜列表
function socketHelper:allianceRankListForDomain(callback,aid)
    self:sendReq("territory.seawar.allianceRankList",{aid=aid},callback)
end

-- 海域争夺战 个人排行榜列表
function socketHelper:userRankListForDomain(callback)
    self:sendReq("territory.seawar.userRankList",{},callback)
end

-- 海域争夺战 领取军团奖励
function socketHelper:getAllianceRewardForDomain(callback,ranking,ismaster)
    local params = {ranking=ranking}
    if ismaster then
        params.ismaster = ismaster
    end
    self:sendReq("territory.seawar.allianceRankReward",params,callback)
end

-- 海域争夺战 领取个人奖励
function socketHelper:getPersonRewardForDomain(callback,ranking)
    self:sendReq("territory.seawar.userRankReward",{ranking=ranking},callback)
end

-- 海域争夺战 请求建筑耐久
function socketHelper:getBuildDurableForDomain(callback,aid,bid)
    self:sendReq("territory.seawar.getDura",{aid=aid,bid=bid},callback)
end

-- 海域争夺战 请求队列状态
function socketHelper:getSlotInfoForDomain(callback,cronid)
    self:sendReq("territory.seawar.fleetStatus",{cronid=cronid},callback)
end

-- 海域争夺战 后端检测是否有队列未处理
function socketHelper:checkFleetSlotForDomain(callback)
    self:sendReq("territory.seawar.fleetCheck",{},callback)
end

-- 海域争夺战 报名
function socketHelper:signUpForDomain(callback)
    self:sendReq("territory.seawar.apply",{},callback)
end

-- 海域争夺战 初始化
function socketHelper:initDataForDomain(callback,aid)
    self:sendReq("territory.seawar.get",{aid=aid},callback)
end

-- 海域争夺战 三合一（报名列表、建筑状态列表、敌军来袭列表）
function socketHelper:getThreeListForDomain(callback,aid)
    self:sendReq("territory.seawar.applyList",{aid=aid},callback)
end

--宝石加工厂_刷新
function socketHelper:jewelfactory_refresh(callback)
    self:sendReq("active.jewelfactory.refresh",{},callback)
end

--宝石加工厂_抽奖
function socketHelper:jewelfactory_lottery(free,num,callback)
    self:sendReq("active.jewelfactory.lottery",{free=free,num=num},callback)
end

--宝石加工厂_获奖记录
function socketHelper:jewelfactory_getReportLog(callback)
    self:sendReq("active.jewelfactory.getReportLog",{},callback)
end

--宝石加工厂_排行榜
function socketHelper:jewelfactory_ranklist(callback)
    self:sendReq("active.jewelfactory.ranklist",{},callback)
end

--宝石加工厂_领取排行榜奖励
function socketHelper:jewelfactory_rankreward(rank,callback)
    self:sendReq("active.jewelfactory.rankreward",{rank=rank},callback)
end

--空中打击获取飞机信息
function socketHelper:planeGet(callback)
    self:sendReq("plane.plane.get",{},callback)
end

--空中打击解锁飞机请求
-- function socketHelper:planeUnlock(pid,callback)
    -- self:sendReq("plane.plane.unlock",{pid=pid},callback)
-- end

--空中打击抽取技能请求
function socketHelper:planeLottery(cmd,count,callback)
    self:sendReq(cmd,{count=count},callback)
end

--空中打击技能转配和卸载  action=1装配，2卸载；line：哪个飞机；pos：技能装配或卸载的位置；sid技能id
function socketHelper:planeSkillEquipOrRemove(action,line,pos,sid,callback)
    self:sendReq("plane.skill.used",{action=action,line=line,pos=pos,sid=sid},callback)
end

--空中打击技能升级 useGems：是否使用金币；sid：升级的技能；line飞机的解锁顺序
function socketHelper:planeSkillUpgrade(sid,line,useGems,callback)
    self:sendReq("plane.upgrade.levelup",{useGems=useGems,sid=sid,plane=line},callback)
end

-- 飞机技能融合
-- elist：装备列表
-- useGems：是否使用金币
function socketHelper:planeSkillAdvance(slist,useGems,callback)
    self:sendReq("plane.skill.upgrade",{slist=slist,useGems=useGems},callback)
end

--飞机技能分解  clist：批量分解的技能品阶列表  sid：要分解的单个技能
function socketHelper:planeSkillSell(sid,clist,callback)
    self:sendReq("plane.skill.resolve",{clist=clist,sid=sid},callback)
end--圣帕特里克_刷新
function socketHelper:dresshat_refresh(callback)
    self:sendReq("active.dresshat.refresh",{},callback)
end

--圣帕特里克_捐献
function socketHelper:dresshat_contribute(callback)
    self:sendReq("active.dresshat.contribute",{},callback)
end

--圣帕特里克_累计充值领奖
function socketHelper:dresshat_charge(callback)
    self:sendReq("active.dresshat.charge",{},callback)
end

--圣帕特里克_领取全服奖励
function socketHelper:dresshat_gift(id,callback)
    self:sendReq("active.dresshat.gift",{id=id},callback)
end

--圣帕特里克_商店兑换
function socketHelper:dresshat_exchange(id,n,callback)
    self:sendReq("active.dresshat.exchange",{id=id,n=n},callback)
end

--圣帕特里克_facebook分享地址
function socketHelper:dresshat_fbURL(callback)
    self:sendReq("active.dresshat.fbURL",{},callback)
end

--圣帕特里克_facebook奖励
function socketHelper:dresshat_fbreward(callback)
    self:sendReq("active.dresshat.fbreward",{},callback)
end
--前进吧潜艇君_刷新
function socketHelper:fleetgo_refresh(callback)
    self:sendReq("fleetgo.refresh",{},callback)
end

--前进吧潜艇君_开始游戏
function socketHelper:fleetgo_start(callback)
    self:sendReq("fleetgo.start",{},callback)
end

--前进吧潜艇君_结束游戏
function socketHelper:fleetgo_over(km,num,callback)
    self:sendReq("fleetgo.over",{km=km,num=num},callback)
end

--前进吧潜艇君_排行榜
function socketHelper:fleetgo_rank(callback)
    self:sendReq("fleetgo.rank",{},callback)
end

--前进吧潜艇君_任务列表
function socketHelper:fleetgo_tasklist(callback)
    self:sendReq("fleetgo.tasklist",{},callback)
end

--前进吧潜艇君_领取任务奖励
function socketHelper:fleetgo_taskreward(type,p,callback)
    self:sendReq("fleetgo.taskreward",{type=type,p=p},callback)
end

--前进吧潜艇君_日志
function socketHelper:fleetgo_report(callback)
    self:sendReq("fleetgo.report",{},callback)

end
--百级成就签到
function socketHelper:acBaijiSign(callback)
    self:sendReq("active.levelopen.signgift",{},callback)
end
--百级成就冲级劵兑换(num 兑换次数)
function socketHelper:acBaijiExchange(callback,num)
    self:sendReq("active.levelopen.welgift",{num=num},callback)
end
--百级成就领取任务奖励
function socketHelper:acBaijiGetTaskReward(callback,tType,tNum)
    self:sendReq("active.levelopen.taskreward",{type=tType,num=tNum},callback)
end
--百级成就初始化任务信息
function socketHelper:acBaijiInitData(callback)
    self:sendReq("active.levelopen.refresh",{},callback)
end
--百级成就升级任务
function socketHelper:acBaijiUpgradeTask(callback,tType)
    self:sendReq("active.levelopen.uptask",{type=tType},callback)
end
--获取百级成就排行榜信息
function socketHelper:acBaijiGetRankData(callback)
    self:sendReq("active.levelopen.ranklist",{},callback)
end
--百级成就领取排行奖励
function socketHelper:acBaijiGetRankReward(callback,userRank)
    self:sendReq("active.levelopen.bigreward",{rank=userRank},callback)
end
-- 射击表演_刷新
function socketHelper:dresshat_refresh(callback)
    self:sendReq("active.dresshat.refresh",{},callback)
end

-- 射击表演_刷新
function socketHelper:shoot_refresh(callback)
    self:sendReq("active.shoot.refresh",{},callback)
end

-- 射击表演_领取任务奖励
function socketHelper:shoot_taskgift(index,callback)
    self:sendReq("active.shoot.taskgift",{index=index},callback)
end

-- 射击表演_抽奖
function socketHelper:shoot_lottery(free,num,callback)
    self:sendReq("active.shoot.lottery",{free=free,num=num},callback)
end

-- 射击表演_记录
function socketHelper:shoot_getReportLog(callback)
    self:sendReq("active.shoot.getReportLog",{},callback)
end

--召回付费礼包_刷新
function socketHelper:active_recallpay_refresh(callback)
    self:sendReq("active.recallpay.refresh",{},callback)
end

--召回付费礼包_领取礼包
function socketHelper:active_recallpay_reward(callback)
    self:sendReq("active.recallpay.reward",{},callback)
end

--愚人节大作战-刷新数据
function socketHelper:foolday2018_get(callback)
    self:sendReq("active.foolday2018.get",{},callback)
end

--愚人节大作战-刷新个人任务
function socketHelper:foolday2018_refreshTask(callback)
    self:sendReq("active.foolday2018.refreshTask",{},callback)
end

--愚人节大作战-领取个人任务
function socketHelper:foolday2018_pTaskReward(tid,callback)
    self:sendReq("active.foolday2018.pTaskReward",{tid=tid},callback)
end

--愚人节大作战-捐献
function socketHelper:foolday2018_donate(itemId,num,callback)
    self:sendReq("active.foolday2018.donate",{itemId=itemId,num=num},callback)
end

--愚人节大作战-捐献大奖领取
function socketHelper:foolday2018_donateBigReward(callback)
    self:sendReq("active.foolday2018.donateBigReward",{},callback)
end

--愚人节大作战-领取捐献奖励
function socketHelper:foolday2018_donateReward(itemId,callback)
    self:sendReq("active.foolday2018.donateReward",{itemId=itemId},callback)
end

--愚人节大作战-购买礼包
function socketHelper:foolday2018_buy(callback)
    self:sendReq("active.foolday2018.buy",{},callback)
end

--愚人节大作战-军团任务奖励领取
function socketHelper:foolday2018_aTaskReward(tid,callback)
    self:sendReq("active.foolday2018.aTaskReward",{tid=tid},callback)
end

--愚人节大作战-充值礼包
function socketHelper:foolday2018_rechargeReward(num,callback)
    self:sendReq("active.foolday2018.rechargeReward",{num=num},callback)
end

--愚人节大作战-排行榜奖励
function socketHelper:foolday2018_rankingReward(ranking,callback)
    self:sendReq("active.foolday2018.rankingReward",{ranking=ranking},callback)
end

--愚人节大作战-军团排行榜
function socketHelper:foolday2018_rankingList(callback)
    self:sendReq("active.foolday2018.rankingList",{},callback)
end

--战力比拼_领取战力奖励
function socketHelper:active_fightrankbasereward(index,callback)
    self:sendReq("active.fightrankbasereward",{index=index},callback)
end

--新服关卡争霸
function socketHelper:active_personalcheckbasereward(callback)
    self:sendReq("active.personalcheckbasereward",{},callback)
end

--钻石轮盘_刷新
function socketHelper:gemwheel_refresh(callback)
    self:sendReq("active.gemwheel.refresh",{},callback)
end

--钻石轮盘_抽奖
function socketHelper:gemwheel_lottery(callback)
    self:sendReq("active.gemwheel.lottery",{},callback)
end

--跨服大比拼 初始化
function socketHelper:serverCompetitionInit(callback)
    self:sendReq("kuafu.zzbp.getcfg",{},callback)
end

--跨服大比拼 个人积分奖励领取
function socketHelper:serverCompetitionPersonPointReward(callback,itemid)
    self:sendReq("kuafu.zzbp.preward",{itemid=itemid},callback)
end

--跨服大比拼 本服积分奖励领取
function socketHelper:serverCompetitionServerPointReward(callback,itemid)
    self:sendReq("kuafu.zzbp.sreward",{itemid=itemid},callback)
end

--跨服大比拼 个人排行榜领取奖励
function socketHelper:serverCompetitionPersonRankReward(callback,otherid)
    self:sendReq("kuafu.zzbp.rankreward",{otherid=otherid},callback)
end

--跨服大比拼 个人排行榜请求数据
function socketHelper:serverCompetitionPersonRank(callback)
    self:sendReq("kuafu.zzbp.prank",{},callback)
end

--跨服大比拼 第一服务器领取奖励
function socketHelper:serverCompetitionFirstServerReward(callback)
    self:sendReq("kuafu.zzbp.firstserver",{},callback)
end

--跨服大比拼 可赠送玩家列表
function socketHelper:serverCompetitionRewardGiveList(callback)
    self:sendReq("kuafu.zzbp.sendlist",{},callback)
end

--设置副团长踢出团员的权利(aType 1加权限  0 取消权限)
function socketHelper:alliancePowerToKickOut(aID,uID,aType,auth,callback)
    self:sendReq("alliance.set.setAuth",{aid=aID,memuid=uID,auth=auth,value=aType},callback)
end
--平稳降落_获取任务
function socketHelper:safeend_tasklist(callback)
    self:sendReq("active.safeend.tasklist",{},callback)
end

--平稳降落_领取任务奖励
function socketHelper:safeend_taskreward(type,p,callback)
    self:sendReq("active.safeend.taskreward",{type=type,p=p},callback)
end

--平稳降落_抽奖
function socketHelper:safeend_lottery(free,num,callback)
    self:sendReq("active.safeend.lottery",{free=free,num=num},callback)
end

--平稳降落_记录
function socketHelper:safeend_getReportLog(callback)
    self:sendReq("active.safeend.getReportLog",{},callback)
end
--军事演习多次攻击
function socketHelper:militaryBattleMany(rank,nums,callback,autoGetPointReward)
    local params = {rank=rank,num=nums}
    if autoGetPointReward == true then
        params.p = 1
    end
    self:sendReq("military.sweep",params,callback)
end

--每日功能整合
function socketHelper:user_funmerge(callback)
    self:sendReq("funmerge.refresh",{},callback)
end

--远征军扫荡并领奖
function socketHelper:user_expedraid(callback)
    self:sendReq("funmerge.expedraid",{},callback)
end

--装甲矩阵一键抽奖
function socketHelper:user_armorlottery(callback)
    self:sendReq("funmerge.armorlottery",{},callback)
end

--补给线扫荡
function socketHelper:user_echallengeraid(stpass,etpass,callback)
    self:sendReq("funmerge.echallengeraid",{stpass=stpass,etpass=etpass},callback)
end

--将领扫荡
function socketHelper:user_herolottery(callback)
    self:sendReq("funmerge.herolottery",{},callback)
end

--累计充值2018_刷新
function socketHelper:concharge_refresh(callback)
    self:sendReq("active.concharge.refresh",{},callback)
end

--累计充值2018_领奖
function socketHelper:concharge_reward(item,gift,callback)
    self:sendReq("active.concharge.reward",{item=item,gift=gift},callback)
end




--物资加工_刷新
function socketHelper:goodsproce_refresh(callback)
    self:sendReq("active.goodsproce.refresh",{},callback)
end

--物资加工_抽奖
function socketHelper:goodsproce_lottery(free,num,t,callback)
    self:sendReq("active.goodsproce.lottery",{num=num,free=free,t=t,},callback)
end

--物资加工_记录
function socketHelper:goodsproce_getReportLog(callback)
    self:sendReq("active.goodsproce.getReportLog",{},callback)
end

--物资加工_商店兑换
function socketHelper:goodsproce_exchange(id,n,callback)
    self:sendReq("active.goodsproce.exchange",{id=id,n=n,},callback)
end

-- 世界boss预定自动攻击
function socketHelper:boosBookAttack(callback,flag)
    self:sendReq("boss.book.set",{flag=flag},callback)
end
-- 全民劳动_刷新
function socketHelper:laborday_refresh(callback)
    self:sendReq("active.laborday.refresh",{},callback)
end

-- 全民劳动_任务奖励
function socketHelper:laborday_treward(tid,num,callback)
    self:sendReq("active.laborday.treward",{tid=tid,num=num},callback)
end

-- 全民劳动_积分奖励
function socketHelper:laborday_sreward(item,callback)
    self:sendReq("active.laborday.sreward",{item=item},callback)
end

-- 全民劳动_商店
function socketHelper:laborday_shopping(item,callback)
    self:sendReq("active.laborday.shopping",{item=item},callback)
end

--芯片装配_刷新
function socketHelper:xpzp_refresh(callback)
    self:sendReq("active.xpzp.refresh",{},callback)
end

--芯片装配_抽奖
function socketHelper:xpzp_lottery(free,num,callback)
    self:sendReq("active.xpzp.lottery",{num=num,free=free},callback)
end

--芯片装配_记录
function socketHelper:xpzp_getReportLog(callback)
    self:sendReq("active.xpzp.getReportLog",{},callback)
end

-- 异星卡片_抽奖
function socketHelper:aliencard_lottery(num,free,callback)
    self:sendReq("active.aliencard.lottery",{num=num,free=free},callback)
end

-- 异星卡片_记录
function socketHelper:aliencard_getReportLog(callback)
    self:sendReq("active.aliencard.getReportLog",{num=num,free=free},callback)
end


--超装组件_刷新
function socketHelper:czzj_refresh(callback)
    self:sendReq("active.czzj.refresh",{},callback)
end

--超装组件_商店购买
function socketHelper:czzj_shop(item,num,callback)
    self:sendReq("active.czzj.shop",{item=item,num=num,},callback)
end

--超装组件_记录
function socketHelper:czzj_getReportLog(callback)
    self:sendReq("active.czzj.getReportLog",{},callback)
end

--超装组件_抽奖
function socketHelper:czzj_lottery(free,num,callback)
    self:sendReq("active.czzj.lottery",{free=free,num=num,},callback)
end


--装配超级装备
function socketHelper:superEquipSetMaster(masterId,equipId,posIndex,callback)
    self:sendReq("sequip.master.set",{mid=masterId,eid=equipId,p=posIndex},callback)
end

--卸下超级装备
function socketHelper:superEquipUnSetMaster(masterId,posIndex,callback)
    self:sendReq("sequip.master.unset",{mid=masterId,p=posIndex},callback)
end

--自动洗炼
function socketHelper:superEquipMasterWashAuto(masterId,washType,washTimeIndex,washSave,callback)
    self:sendReq("sequip.master.autox",{mid=masterId,x=washType,index=washTimeIndex,se=washSave},callback)
end

--洗炼
function socketHelper:superEquipMasterWash(masterId,washType,callback)
    self:sendReq("sequip.master.succinct",{mid=masterId,x=washType},callback)
end

--洗炼 保存
function socketHelper:superEquipMasterWashSave(masterId,callback)
    self:sendReq("sequip.master.upsuccinct",{mid=masterId},callback)
end

--装备工厂装备还原(---注 如果是装备大师的id 需要传服务器生成的id)
function socketHelper:superEquipRevert(equipId,callback)
    self:sendReq("sequip.master.reset",{eid=equipId},callback)
end

function socketHelper:superEquipShopExchange(shopId,buyNum,callback)
    self:sendReq("sequip.master.exchange",{i=shopId,num=buyNum},callback)
end
-- 重金打造_刷新
function socketHelper:zjdz_refresh(callback)
    self:sendReq("active.zjdz.refresh",{},callback)
end

-- 重金打造_抽奖
function socketHelper:zjdz_lottery(callback)
    self:sendReq("active.zjdz.lottery",{},callback)
end

-- 重金打造_领取抽奖卷
function socketHelper:zjdz_welgift(id,callback)
    self:sendReq("active.zjdz.welgift",{id=id},callback)
end

-- 重金打造_排行榜
function socketHelper:zjdz_ranklist(callback)
    self:sendReq("active.zjdz.ranklist",{},callback)
end

-- 重金打造_排行榜大奖
function socketHelper:zjdz_bigreward(rank,callback)
    self:sendReq("active.zjdz.bigreward",{rank=rank},callback)
end

--王牌飞行技能_刷新
function socketHelper:flyskill_refresh(callback)
    self:sendReq("active.flyskill.refresh",{},callback)
end

--王牌飞行技能_抽奖
function socketHelper:flyskill_lottery(free,num,callback)
    self:sendReq("active.flyskill.lottery",{num=num,free=free},callback)
end

--王牌飞行技能_抽奖记录
function socketHelper:flyskill_getReportLog(callback)
    self:sendReq("active.flyskill.getReportLog",{},callback)
end

-- 王牌飞行技能_商店
function socketHelper:flyskill_shopping(item,num,callback)
    self:sendReq("active.flyskill.shopping",{item=item,num=num},callback)
end

-- 王牌飞行技能_大奖
function socketHelper:flyskill_reward(callback)
    self:sendReq("active.flyskill.reward",{},callback)
end
--获得远征军战报详细内容
function socketHelper:expeditionGetlogContent(reportId,callback)
    self:sendReq("expedition.readlog",{id=reportId},callback)
end

-- 一球成名-刷新
function socketHelper:oneshot_refresh(callback)
    self:sendReq("active.oneshot.refresh",{},callback)
end

-- 一球成名-领取消费礼包
function socketHelper:oneshot_gift(n,d,callback)
    self:sendReq("active.oneshot.gift",{n=n,d=d},callback)
end

-- 世界杯-一球定天_刷新
function socketHelper:wxc_refresh(callback)
    self:sendReq("active.worldcupexchange.refresh",{},callback)
end

-- 世界杯-一球定天_兑换
function socketHelper:wxc_exchange(d,item,index,n,callback)
    self:sendReq("active.worldcupexchange.exchange",{d=d,item=item,index=index,n=n},callback)
end

-- 累计天数充值(世界杯)_刷新
function socketHelper:ljtscz_refresh(callback)
    self:sendReq("active.ljtscz.refresh",{},callback)
end

-- 累计天数充值(世界杯)_领取大奖
function socketHelper:ljtscz_bigreward(callback)
    self:sendReq("active.ljtscz.bigreward",{},callback)
end

-- 累计天数充值(世界杯)_商店购买
function socketHelper:ljtscz_shop(item,num,callback)
    self:sendReq("active.ljtscz.shop",{item=item,num=num},callback)
end

-- 累计天数充值(世界杯)_领取每日奖励
function socketHelper:ljtscz_dayreward(day,callback)
    self:sendReq("active.ljtscz.dayreward",{day=day},callback)
end

-- 累计充值(世界杯)_世界杯
function socketHelper:ljczsjb_refresh(callback)
    self:sendReq("active.ljczsjb.refresh",{},callback)
end

-- 累计充值(世界杯)_领奖
function socketHelper:ljczsjb_reward(step,id,callback)
    self:sendReq("active.ljczsjb.reward",{step=step,id=id,},callback)
end

-- 世界杯-一球定天_facebook地址
function socketHelper:worldcupexchange_fbURL(callback)
    self:sendReq("active.worldcupexchange.fbURL",{},callback)
end

-- 世界杯-一球定天_fb分享奖励
function socketHelper:worldcupexchange_fbreward(callback)
    self:sendReq("active.worldcupexchange.fbreward",{},callback)
end
----------------------- 超时空补给舰 ----------------------

-- 超时空补给舰 初始化
function socketHelper:tenderInit(callback)
    self:sendReq("tender.tender.get",{},callback)
end

-- 超时空补给舰 升级
function socketHelper:tenderLevelUp(callback)
    self:sendReq("tender.tender.upgrade",{},callback)
end

-- 超时空补给舰 强化
function socketHelper:tenderUpgrade(callback)
    self:sendReq("tender.tender.enhance",{},callback)
end

-- 超时空补给舰 生产
function socketHelper:tenderProduce(callback,key,acName)
    self:sendReq("tender.supply.produce",{quality=key,acName=acName},callback)
end

-- 超时空补给舰 生产领奖
function socketHelper:tenderProduceCollect(callback,idx)
    self:sendReq("tender.supply.collect",{idx=idx},callback)
end

-- 超时空补给舰 生产加速
function socketHelper:tenderProduceSpeedUp(callback,cost,idx)
    self:sendReq("tender.supply.speedUp",{cost=cost,idx=idx},callback)
end

-- 超时空补给舰 生产加速使用道具
function socketHelper:tenderProduceSpeedUpUseProp(callback,pid,num,idx)
    self:sendReq("tender.supply.speedUpByItem",{item=pid,num=num,idx=idx},callback)
end

-- 超时空补给舰 生产删除
function socketHelper:tenderProduceDelete(callback,idx)
    self:sendReq("tender.supply.cancel",{idx=idx},callback)
end

-- 超时空补给舰 任务购买
function socketHelper:tenderTaskBuy(callback,cost)
    self:sendReq("tender.task.buy",{cost=cost},callback)
end

-- 超时空补给舰 任务更换
function socketHelper:tenderTaskRefresh(callback,idx,tid)
    self:sendReq("tender.task.refresh",{idx=idx,tid=tid},callback)
end

-- 超时空补给舰 任务删除
function socketHelper:tenderTaskRemove(callback,idx,tid)
    self:sendReq("tender.task.remove",{idx=idx,tid=tid},callback)
end

-- 超时空补给舰 任务执行
function socketHelper:tenderTaskExecute(callback,idx,tid,cost,items,itemlack)
    self:sendReq("tender.task.execute",{idx=idx,tid=tid,cost=cost,items=items,itemlack=itemlack},callback)
end

-- 超时空补给舰 任务领奖
-- cost:双倍领奖
function socketHelper:tenderTaskReward(callback,idx,tid,cost)
    self:sendReq("tender.task.reward",{idx=idx,tid=tid,cost=cost},callback)
end

-- 超时空补给舰 补给品使用
function socketHelper:tenderPropUse(callback,idx,pid)
    self:sendReq("tender.supply.use",{idx=idx,quality=pid},callback)
end

-- 超时空补给舰 补给品单个分解
function socketHelper:tenderPropSale(callback,idx,pid)
    self:sendReq("tender.supply.decompose",{idx=idx,quality=pid},callback)
end

-- 超时空补给舰 补给品批量分解
function socketHelper:tenderPropBulkSale(callback,color)
    self:sendReq("tender.supply.batchDecompose",{color=color},callback)
end

-- 超时空补给舰 补给品批量分解
function socketHelper:tenderMaterialSale(callback,items)
    self:sendReq("tender.material.decompose",{items=items},callback)
end

-- 超时空补给舰 商店兑换
function socketHelper:tenderShopBuy(callback,itemId,num)
    self:sendReq("tender.shop.exchange",{itemId=itemId,num=num},callback)
end
----------------------- 超时空补给舰 ----------------------
---------------------------------------------------------



-- 团结之力_刷新
function socketHelper:unitepower_refresh(callback)
    self:sendReq("active.unitepower.refresh",{},callback)
end

-- 团结之力_领取任务奖励
function socketHelper:unitepower_treward(tid,callback)
    self:sendReq("active.unitepower.treward",{tid=tid},callback)
end

-- 团结之力_军团积分奖励
function socketHelper:unitepower_sgift(gid,callback)
    self:sendReq("active.unitepower.sgift",{gid=gid},callback)
end

-- 团结之力_商店购买
function socketHelper:unitepower_shop(sid,index,callback)
    self:sendReq("active.unitepower.shop",{sid=sid,index=index},callback)
end

-- 团结之力_发红包
function socketHelper:unitepower_send(item,callback)
    self:sendReq("active.unitepower.send",{item=item},callback)
end

-- 团结之力_红包列表
function socketHelper:unitepower_baglist(callback)
    self:sendReq("active.unitepower.baglist",{},callback)
end

-- 团结之力_打开(包含抢)
function socketHelper:unitepower_grab(id,callback)
    self:sendReq("active.unitepower.grab",{id=id},callback)
end

-- 团结之力_红包榜
function socketHelper:unitepower_rbrank(callback)
    self:sendReq("active.unitepower.rbrank",{},callback)
end

-- 团结之力_一键抢红包
function socketHelper:unitepower_easygrab(callback)
    self:sendReq("active.unitepower.easygrab",{},callback)
end


--端午节_刷新
function socketHelper:dragonboat_refresh(callback)
    self:sendReq("active.dragonboat.refresh",{},callback)
end

--端午节_抽奖 num:1/5 t:0/1 
function socketHelper:dragonboat_lottery(free,num,t,callback)
    self:sendReq("active.dragonboat.lottery",{num=num,free=free,t=t},callback)
end

--端午节_商店
function socketHelper:dragonboat_shopping(item,num,callback)
    self:sendReq("active.dragonboat.shopping",{item=item,num=num},callback)
end

--端午节_记录
function socketHelper:dragonboat_getReportLog(callback)
    self:sendReq("active.dragonboat.getReportLog",{},callback)
end

-- 德国首冲条件礼包_刷新
function socketHelper:sctjgift_refresh(callback)
    self:sendReq("active.sctjgift.refresh",{},callback)
end

-- 德国首冲条件礼包_领取奖励
function socketHelper:sctjgift_reward(callback)
    self:sendReq("active.sctjgift.reward",{},callback)
end
-- 德国召回_活跃玩家刷新数据
function socketHelper:gerrecall_refresh(callback)
    self:sendReq("active.gerrecall.refresh",{},callback)
end

-- 德国召回_活跃领取召回数量奖励
function socketHelper:gerrecall_hyreward(id,callback)
    self:sendReq("active.gerrecall.hyreward",{id=id},callback)
end

-- 德国召回_活跃领取召回充值奖励
function socketHelper:gerrecall_hycharge(id,callback)
    self:sendReq("active.gerrecall.hycharge",{id=id},callback)
end

-- 德国召回_流失玩家领取回归奖励
function socketHelper:gerrecall_lsreward(callback)
    self:sendReq("active.gerrecall.lsreward",{},callback)
end

-- 德国召回_流失玩家领取回归奖励
function socketHelper:gerrecall_lsrewardByIndex(reIndex,callback)
    self:sendReq("active.gerrecall.lsreward1",{idx=reIndex},callback)
end

-- 德国召回_流失玩家商店
function socketHelper:gerrecall_lsshop(id,callback)
    self:sendReq("active.gerrecall.lsshop",{id=id},callback)
end

-- 德国召回_流失玩家绑定召回码
function socketHelper:gerrecall_bind(code,callback)
    self:sendReq("active.gerrecall.bind",{code=code},callback)
end

-- 德国召回_流失玩家领取充值奖励
function socketHelper:gerrecall_lscharge(id,callback)
    self:sendReq("active.gerrecall.lscharge",{id=id},callback)
end

-- 德国召回_流失玩家领取绑定奖励
function socketHelper:gerrecall_bdreward(callback)
    self:sendReq("active.gerrecall.bdreward",{},callback)
end


--按部就班_刷新
function socketHelper:abjb_refresh(callback)
    self:sendReq("active.abjb.refresh",{},callback)
end

--按部就班_抽奖
function socketHelper:abjb_lottery(free,num,item,callback)
    self:sendReq("active.abjb.lottery",{num=num,free=free,item=item},callback)
end

--按部就班_抽奖记录
function socketHelper:abjb_getReportLog(callback)
    self:sendReq("active.abjb.getReportLog",{},callback)
end

--按部就班_改造船
function socketHelper:abjb_shipupgrade(item,num,callback)
    self:sendReq("active.abjb.shipupgrade",{num=num,item=item},callback)
end
--宝石魔方_刷新
function socketHelper:bsmz_refresh(callback)
    self:sendReq("active.bsmz.refresh",{},callback)
end

-- 宝石魔方_抽奖记录
function socketHelper:bsmz_getReportLog(callback)
    self:sendReq("active.bsmz.getReportLog",{},callback)
end

-- 宝石魔方_抽奖
function socketHelper:bsmz_lottery(free,num,callback)
    self:sendReq("active.bsmz.lottery",{free=free,num=num},callback)
end

-- 宝石魔方_积分排行榜
function socketHelper:bsmz_rankList(callback)
    self:sendReq("active.bsmz.rankList",{},callback)
end

-- 宝石魔方_排行榜奖励
function socketHelper:bsmz_rankReward(rank,callback)
    self:sendReq("active.bsmz.rankReward",{rank=rank},callback)
end

-- 配件大回馈_刷新
function socketHelper:pjdhk_refresh(callback)
    self:sendReq("active.pjdhk.refresh",{},callback)
end

-- 配件大回馈_购买物品
function socketHelper:pjdhk_buy(item,callback)
    self:sendReq("active.pjdhk.buy",{item=item},callback)
end

-- 配件大回馈_体力奖励
function socketHelper:pjdhk_ereward(item,callback)
    self:sendReq("active.pjdhk.ereward",{item=item},callback)
end
-- 球赛竞猜_刷新
function socketHelper:wcguess_refresh(callback)
    self:sendReq("active.wcguess.refresh",{},callback)
end

-- 球赛竞猜_确认下注
function socketHelper:wcguess_confirm(stage,callback)
    self:sendReq("active.wcguess.confirm",{stage=stage},callback)
end

-- 球赛竞猜_竞猜
function socketHelper:wcguess_select(tid,p,stage,callback)
    self:sendReq("active.wcguess.select",{tid=tid,p=p,stage=stage},callback)
end

-- 球赛竞猜_取消下注
function socketHelper:wcguess_cancel(tid,stage,callback)
    self:sendReq("active.wcguess.cancel",{tid=tid,stage=stage},callback)
end

-- num int 购买数量
-- item    string  商品编号
-- cost    int 补充不足球票消耗的钻石
-- 球赛竞猜_购买物品
function socketHelper:wcguess_shop(num,item,cost,callback)
    self:sendReq("active.wcguess.shop",{num=num,item=item,cost=cost},callback)
end

-- 球赛竞猜_兑换球票
function socketHelper:wcguess_exchange(num,callback)
    self:sendReq("active.wcguess.exchange",{num=num},callback)
end

-- 新橙配馈赠_刷新
function socketHelper:cpkznew_refresh(callback)
    self:sendReq("active.cpkznew.refresh",{},callback)
end

-- 新橙配馈赠_领奖
-- "item": 1,---奖励下标
-- "act": 1---1累计充值 2 累计消费
function socketHelper:cpkznew_reward(item,act,callback)
    self:sendReq("active.cpkznew.reward",{item=item,act=act},callback)
end

-- 新橙配馈赠_商店
-- "item": 1,---商品下标
-- "num": 2,---购买商品数量
function socketHelper:cpkznew_shop(item,num,callback)
    self:sendReq("active.cpkznew.shop",{item=item,num=num},callback)
end
--初始化战争塑像系统数据
function socketHelper:getWarStatue(callback,flag)
    local tb={}
    tb["cmd"]="statue.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("初始化战争塑像系统数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],flag)
end

--激活战争塑像将领
function socketHelper:activateStatueHero(action,sid,hid,callback)
    local tb={}
    tb["cmd"]="statue.activate"
    tb["params"]={action=action,sid=sid,hid=hid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("激活战争塑像将领",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 限时充值_刷新
function socketHelper:xscz_refresh(callback)
    self:sendReq("active.xscz.refresh",{},callback)
end

-- 限时充值_领奖
function socketHelper:xscz_reward(item,act,num,callback)
    self:sendReq("active.xscz.reward",{item=item,act=act,num=num},callback)
end
--擦拭铜像_刷新
function socketHelper:cleanmirror_refresh(callback)
    self:sendReq("active.cleanmirror.refresh",{},callback)
end

--擦拭铜像_抽奖
function socketHelper:cleanmirror_lottery(free,num,callback)
    self:sendReq("active.cleanmirror.lottery",{num=num,free=free},callback)
end

--擦拭铜像_抽奖记录
function socketHelper:cleanmirror_getReportLog(callback)
    self:sendReq("active.cleanmirror.getReportLog",{},callback)
end

--擦拭铜像_兑换
-- "ex": 2,--1A组兑换B组 2B组兑换A组
-- "act": 2,--1单次 2快速
-- "id": 1---若ex=1 表示A组中下标；若ex=2 表示兑换A组中下标
function socketHelper:cleanmirror_exchange(ex,act,id,callback)
    self:sendReq("active.cleanmirror.exchange",{ex=ex,act=act,id=id},callback)
end
-- 军团之光_刷新
function socketHelper:jtzg_refresh(callback)
    self:sendReq("active.jtzg.refresh",{},callback)
end

-- 军团之光_充值奖励
function socketHelper:jtzg_reward(item,act,num,callback)
    self:sendReq("active.jtzg.reward",{num=num,item=item,act=act},callback)
end

-- 军团之光_兑换
function socketHelper:jtzg_exchange(item,num,callback)
    self:sendReq("active.jtzg.exchange",{item=item,num=num},callback)
end

-- 军团之光_排行榜
function socketHelper:jtzg_rankingList(aid,callback)
    self:sendReq("active.jtzg.rankingList",{aid=aid},callback)
end

-- 军团之光_排行榜领奖
function socketHelper:jtzg_rankingReward(ranking,callback)
    self:sendReq("active.jtzg.rankingReward",{ranking=ranking},callback)
end
-- 获取推荐可加入军团
function socketHelper:getRecommendAllianceList(callback)
    self:sendReq("alliance.commend",{},callback)
end

-- 获取军团详情
function socketHelper:getAllianceDetail(aid,callback)
    self:sendReq("alliance.getdetails",{aid=aid},callback)
end

--军团发布招募信息
function socketHelper:setAllianceRecritment(callback)
    self:sendReq("alliance.recruit",{},callback)
end

--飞机技能捕获计划_刷新
function socketHelper:fjjnbhjh_refresh(callback)
    self:sendReq("active.fjjnbhjh.refresh",{},callback)
end

--飞机技能捕获计划_抽奖
function socketHelper:fjjnbhjh_getreward(num,free,callback)
    self:sendReq("active.fjjnbhjh.getreward",{num=num,free=free},callback)
end

--飞机技能捕获计划_记录
function socketHelper:fjjnbhjh_getReportLog(callback)
    self:sendReq("active.fjjnbhjh.getReportLog",{},callback)
end

--飞机技能捕获计划_超级武器分解
function socketHelper:fjjnbhjh_decompose(s,callback)
    self:sendReq("active.fjjnbhjh.decompose",{s=s},callback)
end

-- 飞机技能捕获计划_任务奖励
function socketHelper:fjjnbhjh_treward(tid,callback)
    self:sendReq("active.fjjnbhjh.treward",{tid=tid},callback)
end

-- 宝石精研_刷新
function socketHelper:bsjy_refresh(callback)
    self:sendReq("active.bsjy.refresh",{},callback)
end

-- 宝石精研_抽奖
-- "free": 0,----1免费  该字段只能传 0或者1
-- "num": 1,-----抽奖次数  该字段只能传1或10
-- "act": 3-----1抽一次 2抽10次  3vip特权
function socketHelper:bsjy_lottery(free,num,act,callback)
    self:sendReq("active.bsjy.lottery",{num=num,free=free,act=act},callback)
end

-- 宝石精研_记录
function socketHelper:bsjy_getReportLog(callback)
    self:sendReq("active.bsjy.getReportLog",{},callback)
end

-- 宝石精研_商店
-- "sid": 1,---商店编号 只能是1 或者2
-- "gid": "i1",---物品id
-- "num": 1---购买次数
function socketHelper:bsjy_shop(sid,gid,num,callback)
    self:sendReq("active.bsjy.shop",{sid=sid,gid=gid,num=num},callback)
end
-- 残骸打捞_刷新
function socketHelper:chdl_refresh(callback)
    self:sendReq("active.chdl.refresh",{},callback)
end

-- 残骸打捞_抽奖
function socketHelper:chdl_lottery(free,num,t,callback)
    self:sendReq("active.chdl.lottery",{free=free,num=num,t=t,},callback)
end

-- 残骸打捞_记录
function socketHelper:chdl_getReportLog(callback)
    self:sendReq("active.chdl.getReportLog",{},callback)
end

-- act int 单次或者多次
-- ex  string  哪个组
-- aid1    string  兑换消耗的船
-- aid2    string  兑换得到的船
-- 残骸打捞_兑换
function socketHelper:chdl_exchange(act,ex,aid1,aid2,callback)
    self:sendReq("active.chdl.exchange",{act=act,ex=ex,aid1=aid1,aid2=aid2},callback)
end


--军校优等生_刷新
function socketHelper:jxyds_refresh(callback)
    self:sendReq("active.jxyds.refresh",{},callback)
end

--军校优等生_充值奖励
function socketHelper:jxyds_reward(id,callback)
    self:sendReq("active.jxyds.reward",{id=id},callback)
end

--军校优等生_商店
-- "price": 53 ---商品当前价格 用于跟服务器做校验
function socketHelper:jxyds_shop(gid,price,num,callback)
    self:sendReq("active.jxyds.shop",{gid=gid,price=price,num=num},callback)
end

-- 军火限购_刷新
function socketHelper:jhxg_refresh(callback)
    self:sendReq("active.jhxg.refresh",{},callback)
end

-- "act": 2,--1体力 2充值
-- "num": 1----领取次数
-- 军火限购_领奖
function socketHelper:jhxg_reward(act,num,callback)
    self:sendReq("active.jhxg.reward",{act=act,num=num},callback)
end

-- 军火限购_刷新商店
function socketHelper:jhxg_refshop(r,callback)
    self:sendReq("active.jhxg.refshop",{r=r},callback)
end

-- 军火限购_商店购买
function socketHelper:jhxg_shop(id,gid,callback)
    self:sendReq("active.jhxg.shop",{id=id,gid=gid},callback)
end
-- 海域航线_刷新
function socketHelper:hyhx_refresh(callback)
    self:sendReq("active.hyhx.refresh",{},callback)
end

-- 海域航线_任务领奖
function socketHelper:hyhx_treward(i,callback)
    self:sendReq("active.hyhx.treward",{i=i},callback)
end

-- 海域航线_排行榜
function socketHelper:hyhx_rankingList(aid,callback)
    self:sendReq("active.hyhx.rankingList",{aid=aid},callback)
end

-- 海域航线_排行榜奖励
function socketHelper:hyhx_rankingReward(ranking,callback)
    self:sendReq("active.hyhx.rankingReward",{ranking=ranking},callback)
end

-- 海域航线_攻击boss
-- bi  int 本轮中下标
-- bn  int 本轮id
function socketHelper:hyhx_attack(bi,bn,callback)
    self:sendReq("active.hyhx.attack",{bi=bi,bn=bn},callback)
end

-- 海域航线_开启格子上的箱子
-- cost    int 消耗的资源
-- i   int 格子下标
function socketHelper:hyhx_open(cost,i,callback)
    self:sendReq("active.hyhx.open",{cost=cost,i=i},callback)
end

-- 海域航线_移动
-- i   int 移动到下一个格子的下标
function socketHelper:hyhx_move(i,callback)
    self:sendReq("active.hyhx.move",{i=i},callback)
end

-- 海域航线_航线定制（页签2）
function socketHelper:hyhx_route(callback)
    self:sendReq("active.hyhx.route",{},callback)
end

-- 海域航线_领取宝箱奖励
function socketHelper:hyhx_boxreward(callback)
    self:sendReq("active.hyhx.boxreward",{},callback)
end

-- 堆金积玉_刷新
function socketHelper:djjy_refresh(callback)
    self:sendReq("active.djjy.refresh",{},callback)
end

-- 堆金积玉_领取充值奖励
function socketHelper:djjy_reward(d,i,callback)
    self:sendReq("active.djjy.reward",{d=d,i=i},callback)
end

-- 堆金积玉_积分奖励
function socketHelper:djjy_sreward(i,callback)
    self:sendReq("active.djjy.sreward",{i=i},callback)
end
-- 远洋出征 初始化
function socketHelper:oceanExpeditionInit(callback)
    self:sendReq("oceanexpedition.get.init",{},callback)
end

-- 远洋出征 报名
function socketHelper:oceanExpeditionSign(callback)
    self:sendReq("oceanexpedition.set.apply",{},callback)
end

-- 远洋出征 竞选元帅
function socketHelper:oceanExpeditionMaster(callback)
    self:sendReq("oceanexpedition.set.setmarshal",{},callback)
end

-- 远洋出征 取消竞选
function socketHelper:oceanExpeditionMasterCancel(callback,act)
    self:sendReq("oceanexpedition.set.cancel",{act=act},callback)
end

-- 远洋出征 申请队长
function socketHelper:oceanExpeditionTeamLeader(callback)
    self:sendReq("oceanexpedition.set.captain",{},callback)
end

-- 远洋出征 服内名单 act: 1=竞选元帅 2=竞选队长 3=报名列表 4=服内已确定参赛成员
function socketHelper:oceanExpeditionMemberList(callback,act)
    self:sendReq("oceanexpedition.get.list",{act=act},callback)
end

-- 远洋出征 保存阵型
function socketHelper:oceanExpeditionFormationSave(callback,formation)
    self:sendReq("oceanexpedition.set.formation",{formation=formation},callback)
end

-- 远洋出征 保存队员出战顺序 
function socketHelper:oceanExpeditionSaveMemberBattleIdx(callback,members)
    self:sendReq("oceanexpedition.set.teamMembers",{members=members},callback)
end

-- 远洋出征 设置部队
function socketHelper:oceanExpeditionSaveTroops(callback,fleetinfo,hero,equip,plane,heroList,sequipSkill,at)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,heroList=heroList,sequipSkill=sequipSkill,at=at}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_YYCZ)
    self:sendReq("oceanexpedition.set.troops",tb,callback)
end

-- 远洋出征 对阵列表
function socketHelper:oceanExpeditionShopInit(callback)
    self:sendReq("oceanexpedition.get.shop",{},callback)
end

-- 远洋出征 助威献花
function socketHelper:oceanExpeditionCheerFlowers(callback,selectNum,costGems,bid)
    self:sendReq("oceanexpedition.set.morale",{bid=bid,flowers=selectNum,gems=costGems},callback)
end

-- 远洋出征 设置队伍旗帜
function socketHelper:oceanExpeditionSetFlag(callback,flag)
    self:sendReq("oceanexpedition.set.flag",{flag=flag},callback)
end

-- 远洋出征 本服战队
function socketHelper:oceanExpeditionMyServerTeams(callback,bid)
    self:sendReq("oceanexpedition.get.corps",{bid=bid},callback)
end

-- 远洋出征 我的队伍信息
function socketHelper:oceanExpeditionMyTeamInfo(callback,bid,tid)
    self:sendReq("oceanexpedition.get.team",{bid=bid,tid=tid},callback)
end

-- 远洋出征 申请队伍
function socketHelper:oceanExpeditionApplyTeam(callback,tid)
    self:sendReq("oceanexpedition.set.appteam",{tid=tid},callback)
end

-- 远洋出征 队员退出队伍
function socketHelper:oceanExpeditionQuitTeam(callback)
    self:sendReq("oceanexpedition.set.quit",{},callback)
end

-- 远洋出征 申请列表
function socketHelper:oceanExpeditionApplyTeamList(callback)
    self:sendReq("oceanexpedition.get.applist",{},callback)
end

-- 远洋出征 同意队员申请
function socketHelper:oceanExpeditionPassApplyTeam(callback,targid)
    self:sendReq("oceanexpedition.set.pass",{targid=targid},callback)
end

-- 远洋出征 拒绝队员申请
function socketHelper:oceanExpeditionRefuseApplyTeam(callback,targid)
    self:sendReq("oceanexpedition.set.refuse",{targid=targid},callback)
end

-- 远洋出征 同意全部申请
function socketHelper:oceanExpeditionPassApplyTeamOneKey(callback)
    self:sendReq("oceanexpedition.set.easypass",{},callback)
end

-- 远洋出征 拒绝全部申请
function socketHelper:oceanExpeditionRefuseApplyTeamOneKey(callback)
    self:sendReq("oceanexpedition.set.easyrefuse",{},callback)
end

-- 远洋出征 查看队员部队信息
function socketHelper:oceanExpeditionMemberTroopInfo(callback,bid,uid)
    self:sendReq("oceanexpedition.get.member",{bid=bid,mid=uid},callback)
end

-- 远洋出征 队长踢出队员
function socketHelper:oceanExpeditionRemoveMember(callback,uid)
    self:sendReq("oceanexpedition.set.remove",{targid=uid},callback)
end

-- 远洋出征 商店兑换
function socketHelper:oceanExpeditionShopBuy(callback,id,sid,num,score)
    self:sendReq("oceanexpedition.set.shop",{id=id,sid=sid,num=num,score=score},callback)
end

--获取成就系统数据
function socketHelper:getAchievement(callback,waitingFlag)
    local tb={}
    tb["cmd"]="achievement.achievement.get"
    tb["params"]={}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("获取成就系统数据",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"],waitingFlag)
end

--成就系统 激活并领奖
--@ _atype:类型 1-个人,2-全服
--@ _aid:成就id
function socketHelper:achievementReward(_atype,_aid,callback)
    local tb={}
    tb["cmd"]="achievement.achievement.reward"
    tb["params"]={atype=_atype,aid=_aid}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("成就系统 激活并领奖",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--成就系统选择要显示的奖杯
--params：action:类型 1选择成就模块要显示的奖杯 2选择各模块里全服成就线需要显示的奖杯，aid:成就线id，stype:1个人,2全服(type==1时)，index:全服成就类别索引（格式：{成就id，子成就id}）
--选择模块时传入 action，aid，stype三个参数；选择各模块全服成就奖杯时传入 action，aid，stype，index四个参数
function socketHelper:achievementCup(action,aid,stype,index,callback)
    local tb={}
    tb["cmd"]="achievement.achievement.cup"
    tb["params"]={action=action,aid=aid,stype=stype,index=index}
    self:addBaseInfo(tb)
    local requestStr=G_Json.encode(tb)
    print("成就系统 选择要显示的奖杯",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--获取成就系统排行榜
function socketHelper:achievementRank(callback)
    self:sendReq("achievement.achievement.rankingList",{},callback)
end

--成就系统点赞uid 被点赞玩家id
function socketHelper:achievementLike(uid,callback)
    self:sendReq("achievement.achievement.like",{likeUid=uid},callback)
end

--成就系统取消点赞uid 被取消点赞玩家id
function socketHelper:achievementUnLike(uid,callback)
    self:sendReq("achievement.achievement.unlike",{likeUid=uid},callback)
end

--成就系统获取点赞信息
function socketHelper:achievementIsLiked(uid,callback)
    self:sendReq("achievement.achievement.hasLiked",{likeUid=uid},callback)
end

-- 番茄大作战_页签一刷新
function socketHelper:fqdzz_refresh(callback)
    self:sendReq("active.fqdzz.refresh",{},callback)
end

-- 番茄大作战_页签一任务奖励
function socketHelper:fqdzz_treward(i,callback)
    self:sendReq("active.fqdzz.treward",{i=i},callback)
end

-- 番茄大作战_页签一详情
function socketHelper:fqdzz_getdetails(callback)
    self:sendReq("active.fqdzz.getdetails",{},callback)
end

-- 番茄大作战_页签一一键领取
function socketHelper:fqdzz_areward(callback)
    self:sendReq("active.fqdzz.areward",{},callback)
end

-- 番茄大作战_排行榜 aid:军团id
function socketHelper:fqdzz_rankingList(aid,callback)
    self:sendReq("active.fqdzz.rankingList",{aid=aid},callback)
end

-- 番茄大作战_排行榜奖励
function socketHelper:fqdzz_rankingReward(ranking,callback)
    self:sendReq("active.fqdzz.rankingReward",{ranking=ranking},callback)
end

-- 番茄大作战_第二页刷新
function socketHelper:fqdzz_refresh2(callback)
    self:sendReq("active.fqdzz.refresh2",{},callback)
end

-- 番茄大作战_第二页领军团积分奖励
function socketHelper:fqdzz_sreward(i,callback)
    self:sendReq("active.fqdzz.sreward",{i=i},callback)
end

-- 番茄大作战_扔番茄
function socketHelper:fqdzz_throw(i,act,aid,zid,callback)
    self:sendReq("active.fqdzz.throw",{i=i,act=act,aid=aid,zid=zid},callback)
end
-- 果树工程_刷新
function socketHelper:gsgc_refresh(callback)
    self:sendReq("active.gsgc.refresh",{},callback)
end

-- 果树工程_果实奖励
function socketHelper:gsgc_gift(i,callback)
    self:sendReq("active.gsgc.gift",{i=i},callback)
end

-- 果树工程_商店兑换
function socketHelper:gsgc_shop(i,num,callback)
    self:sendReq("active.gsgc.shop",{i=i,num=num},callback)
end

-- 果树工程_抽奖
function socketHelper:gsgc_lottery(free,num,callback)
    self:sendReq("active.gsgc.lottery",{free=free,num=num},callback)
end

-- 果树工程_抽奖记录
function socketHelper:gsgc_getReportLog(callback)
    self:sendReq("active.gsgc.getReportLog",{},callback)
end

-- 海兵方阵商店兑换橙色方阵
function socketHelper:armorMatrixShopBuy(callback,item,costGem,costItems)
    self:sendReq("armor.shop",{item=item,costGem=costGem,costItems=costItems},callback)
end

-- 通用充值商店_刷新
function socketHelper:tyczsd_refresh(callback)
    self:sendReq("active.tyczsd.refresh",{},callback)
end

-- 通用充值商店_刷新
function socketHelper:tyczsd_shop(i,n,callback)
    self:sendReq("active.tyczsd.shop",{i=i,n=n},callback)
end


-- 新版小助手_获取问卷调查列表
function socketHelper:getLittleHelperQuestionList(callback)
    self:sendReq("questions.questions.list",{},callback)
end

-- 新版小助手_获取问卷调查内容
function socketHelper:getQuestionDetail(questionId,callback)
    self:sendReq("questions.questions.get",{qid=questionId},callback)
end

-- 新版小助手_提交问卷调查
function socketHelper:littleHelperCommitQuestion(questionId, answers, callback)
    self:sendReq("questions.questions.sub",{qid=questionId,ans=answers},callback)
end
-- 金秋祈福_刷新
function socketHelper:jqqf_refresh(callback)
    self:sendReq("active.jqqf.refresh",{},callback)
end

-- 金秋祈福_抽奖
function socketHelper:jqqf_lottery(free,num,callback)
    self:sendReq("active.jqqf.lottery",{free=free,num=num},callback)
end

-- 金秋祈福_奖励记录
function socketHelper:jqqf_getReportLog(callback)
    self:sendReq("active.jqqf.getReportLog",{},callback)
end

-- 金秋祈福_单笔充值奖励
function socketHelper:jqqf_charge(i,callback)
    self:sendReq("active.jqqf.charge",{i=i},callback)
end

-- 金秋祈福_商店兑换
function socketHelper:jqqf_shop(i,num,callback)
    self:sendReq("active.jqqf.shop",{i=i,num=num},callback)
end


-- 三周年_纪念币商店_刷新
function socketHelper:jnbsd_refresh(callback)
    self:sendReq("active.jnbsd.refresh",{},callback)
end

-- 三周年_纪念币商店_兑换
function socketHelper:jnbsd_shop(i,n,callback)
    self:sendReq("active.jnbsd.shop",{i=i,n=n},callback)
end

-- 三周年_无畏远方_刷新
function socketHelper:wwyf_refresh(callback)
    self:sendReq("active.wwyf.refresh",{},callback)
end

-- 三周年_无畏远方_领奖
function socketHelper:wwyf_careerreward(i,callback)
    self:sendReq("active.wwyf.careerreward",{i=i},callback)
end

-- 三周年_无畏远方_特别礼包
function socketHelper:wwyf_gift(i,callback)
    self:sendReq("active.wwyf.gift",{i=i},callback)
end

-- 三周年_无畏远方_facebook地址
function socketHelper:wwyf_fbURL(callback)
    self:sendReq("active.wwyf.fbURL",{},callback)
end

-- 三周年_无畏远方_fb分享奖励
function socketHelper:wwyf_fbreward(callback)
    self:sendReq("active.wwyf.fbreward",{},callback)
end

-- 三周年_冲破_boss
function socketHelper:cpem_boss(callback)
    self:sendReq("active.cpem.boss",{},callback)
end

-- 三周年_冲破_任务
function socketHelper:cpem_task(callback)
    self:sendReq("active.cpem.task",{},callback)
end

-- 三周年_冲破_军团排行
function socketHelper:cpem_rankingList(callback)
    self:sendReq("active.cpem.rankingList",{},callback)
end

-- 三周年_冲破_攻击boss
function socketHelper:cpem_attack(p,num,callback)
    self:sendReq("active.cpem.attack",{p=p,num=num},callback)
end

-- 三周年_冲破_购买礼包任务
function socketHelper:cpem_buygift(callback)
    self:sendReq("active.cpem.buygift",{},callback)
end

--三周年_冲破_军团排行奖励
function socketHelper:cpem_rankingReward(ranking,callback)
    self:sendReq("active.cpem.rankingReward",{ranking=ranking},callback)
end

-- 三周年_冲破_军团内排行
function socketHelper:cpem_damagerank(callback)
    self:sendReq("active.cpem.damagerank",{},callback)
end

-- 三周年_充值返利_刷新
function socketHelper:sznczfl_refresh(callback)
    self:sendReq("active.sznczfl.refresh",{},callback)
end

-- 三周年_充值返利_返利
function socketHelper:sznczfl_rebate(callback)
    self:sendReq("active.sznczfl.rebate",{},callback)
end

-- 异星超乐透__刷新
function socketHelper:yxclt_refresh(callback)
    self:sendReq("active.yxclt.refresh",{},callback)
end

-- 异星超乐透__抽奖
function socketHelper:yxclt_lottery(free,num,tp,callback)
    self:sendReq("active.yxclt.lottery",{free=free,num=num,tp=tp},callback)
end

-- 异星超乐透__任务
function socketHelper:yxclt_tasks(tid,callback)
    self:sendReq("active.yxclt.tasks",{tid=tid},callback)
end

-- 异星超乐透__记录
function socketHelper:yxclt_getReportLog(callback)
    self:sendReq("active.yxclt.getReportLog",{},callback)
end
-- 群峰来袭2018
function socketHelper:Qflx2018(action,num,callback)
    self:sendReq("active.qflx2018",{action=action,num=num},callback)
end

-- 国庆七天乐_刷新
function socketHelper:nationalday2018_refresh(callback)
    self:sendReq("active.nationalday2018.refresh",{},callback)
end

-- 国庆七天乐_功勋奖励
function socketHelper:nationalday2018_gxreward(i,callback)
    self:sendReq("active.nationalday2018.gxreward",{i=i},callback)
end

-- 国庆七天乐_任务进度奖励
function socketHelper:nationalday2018_jdreward(d,callback)
    self:sendReq("active.nationalday2018.jdreward",{d=d},callback)
end

-- 国庆七天乐_排行榜
function socketHelper:nationalday2018_rankingList(callback)
    self:sendReq("active.nationalday2018.rankingList",{},callback)
end

-- 国庆七天乐_排行榜奖励
function socketHelper:nationalday2018_rankingReward(ranking,callback)
    self:sendReq("active.nationalday2018.rankingReward",{ranking=ranking},callback)
end

-- 国庆七天乐_祝福奖励
function socketHelper:nationalday2018_zfreward(i,callback)
    self:sendReq("active.nationalday2018.zfreward",{i=i},callback)
end

-- 国庆七天乐_任务奖励
function socketHelper:nationalday2018_treward(d,tid,callback)
    self:sendReq("active.nationalday2018.treward",{d=d,tid=tid},callback)
end


-- VIP礼包_刷新
function socketHelper:VIPlb_refresh(callback)
    self:sendReq("active.VIPlb.refresh",{},callback)
end

-- VIP礼包_礼包
function socketHelper:VIPlb_viplb(id,callback)
    self:sendReq("active.VIPlb.viplb",{id=id},callback)
end
-- 极品融合器 初始化
function socketHelper:bestMixerInit(callback)
    self:sendReq("amixer.get",{},callback)
end

-- 极品融合器 获取模块数据
function socketHelper:bestMixerGetModule(callback,pType)
    local cmd = "amixer.get"
    if pType==1 then
        cmd = cmd..".sequip"
    elseif pType==2 then
        cmd = cmd..".armor"
    elseif pType==3 then
        cmd = cmd..".accessory"
    elseif pType==4 then
        cmd = cmd..".alienWeapon"
    elseif pType==5 then
        cmd = cmd..".badge"
    end
    self:sendReq(cmd,{},callback)
end

-- 极品融合器 投入材料
function socketHelper:bestMixerSetModule(callback,pType,items,coin)
    local cmd = "amixer.set"
    if pType==1 then
        cmd = cmd..".sequip"
    elseif pType==2 then
        cmd = cmd..".armor"
    elseif pType==3 then
        cmd = cmd..".accessory"
    elseif pType==4 then
        cmd = cmd..".alienWeapon"
    elseif pType==5 then
        cmd = cmd..".badge"
    end
    self:sendReq(cmd,{items=items,coin=coin},callback)
end

-- 极品融合器 珍品分配
function socketHelper:bestMixerItemAllot(callback,idx,item,member)
    self:sendReq("amixer.item.allot",{idx=idx,item=item,member=member},callback)
end

-- 极品融合器 珍品购买
function socketHelper:bestMixerItemBuy(callback,idx,item,len)
    self:sendReq("amixer.item.buy",{idx=idx,item=item,cnt=len},callback)
end

-- 极品融合器 需求珍品
function socketHelper:bestMixerItemNeed(callback,item,text)
    self:sendReq("amixer.item.request",{item=item,text=text},callback)
end

-- 极品融合器 代币商店兑换道具
function socketHelper:bestMixerShopBuy(callback,item,num,coin)
    self:sendReq("amixer.shop.buy",{item=item,num=num,coin=coin},callback)
end

-- 极品融合器 珍品记录
function socketHelper:bestMixerItemRecord(callback)
    self:sendReq("amixer.item.log",{},callback)
end

-- 无限火力2018
function socketHelper:active_luckcard2018(free,action,aname,num,callback)
    self:sendReq("active.luckcard2018",{action=action,free=free,aname=aname,num=num},callback)
end

-- 拼多多_刷新
function socketHelper:pdd_refresh(callback)
    self:sendReq("active.pdd.refresh",{},callback)
end

-- 拼多多_直接购or发起
-- "id":1,    --商品id
-- "p":2,     -- 0直接购买 1拼一拼 2发起拼单
-- "bn":3   -- 购买/拼单数量
function socketHelper:pdd_buy(id,p,bn,callback)
    self:sendReq("active.pdd.buy",{id=id,p=p,bn=bn},callback)
end

-- 拼多多_列表页
function socketHelper:pdd_page(id,callback)
    self:sendReq("active.pdd.page",{id=id},callback)
end

-- 拼多多_参与拼单or购买
-- "id":1,                        --商品id
-- "p":1,                         --1拼单 2购买
-- "key":"4000354lt1978098730"    --拼单号
function socketHelper:pdd_pinorbuy(id,p,key,bn,callback)
    self:sendReq("active.pdd.pinorbuy",{id=id,p=p,key=key,bn=bn},callback)
end

-- 拼多多_分享
function socketHelper:pdd_getPage(orderId,callback)
    self:sendReq("active.pdd.getPage",{orderId=orderId},callback)
end
-------------------------------------------------------------------
-- 战机补给点_刷新
function socketHelper:zjbjd_refresh(callback)
    self:sendReq("active.zjbjd.refresh",{},callback)
end

-- 战机补给点_任务奖励
function socketHelper:zjbjd_treward(i,callback)
    self:sendReq("active.zjbjd.treward",{i=i},callback)
end

-- 战机补给点_进度箱奖励
function socketHelper:zjbjd_gift(i,callback)
    self:sendReq("active.zjbjd.gift",{i=i},callback)
end

-- 战机补给点_合成令牌
function socketHelper:zjbjd_compose(num,callback)
    self:sendReq("active.zjbjd.compose",{num=num},callback)
end

-- 战机补给点_兑换（抽奖）
function socketHelper:zjbjd_lottery(num,callback)
    self:sendReq("active.zjbjd.lottery",{num=num},callback)
end

-- 战机补给点_记录
function socketHelper:zjbjd_getReportLog(callback)
    self:sendReq("active.zjbjd.getReportLog",{},callback)
end

-- 战机商店_刷新
function socketHelper:zjsd_refresh(callback)
    self:sendReq("active.zjsd.refresh",{},callback)
end

-- 战机商店_领取任务奖励
function socketHelper:zjsd_treward(i,callback)
    self:sendReq("active.zjsd.treward",{i=i},callback)
end

-- 战机商店_兑换商店
function socketHelper:zjsd_shop(i,num,callback)
    self:sendReq("active.zjsd.shop",{i=i,num=num},callback)
end
-- 欢乐积分_刷新
function socketHelper:hljf_refresh(callback)
    self:sendReq("active.hljf.refresh",{},callback)
end

-- 欢乐积分_抽奖
function socketHelper:hljf_lottery(free,p,lk,num,callback)
    self:sendReq("active.hljf.lottery",{free=free,p=p,lk=lk,num=num},callback)
end

-- 欢乐积分_获取记录
function socketHelper:hljf_getReportLog(callback)
    self:sendReq("active.hljf.getReportLog",{},callback)
end

-- 欢乐积分_兑换
function socketHelper:hljf_exchange(id,num,callback)
    self:sendReq("active.hljf.exchange",{id=id,num=num},callback)
end


--指挥官徽章
function socketHelper:medalGetData(callback)
    self:sendReq("badge.badge.init",{},callback)
end

function socketHelper:medalGetFubenData(callback)
    self:sendReq("badge.badge.challenge",{},callback)
end

function socketHelper:medalDoUpgrade(medalId,times,callback)
    self:sendReq("badge.badge.upgrade",{id=medalId,level=times},callback)
end

function socketHelper:medalDoBreakThrough(medalId,callback)
    self:sendReq("badge.badge.break",{id=medalId},callback)
end

function socketHelper:wearMedal(medalId,callback)
    self:sendReq("badge.badge.set",{id=medalId},callback)
end

function socketHelper:takeOffMedal(medalId,callback)
    self:sendReq("badge.badge.unset",{id=medalId},callback)
end


function socketHelper:composeMedal(fragmentId,num,callback)
    self:sendReq("badge.badge.compose",{id=fragmentId,n=num},callback)
end


function socketHelper:decomposeMedal(medalIds,callback)
    self:sendReq("badge.badge.decompose",{ids=medalIds},callback)
end

function socketHelper:decomposeMedalFragment(fragmentId,num,callback)
    self:sendReq("badge.badge.defragment",{id=fragmentId,n=num},callback)
end

function socketHelper:buyMedalFuBenNum(callback)
    self:sendReq("badge.badge.buy",{},callback)
end

function socketHelper:medalStartBattle(data,callback)
    self:sendReq("badge.badge.battle",data,callback)
end

function socketHelper:medalStartRaid(data,callback)
    self:sendReq("badge.badge.raid",data,callback)
end

function socketHelper:medalStartBattleForAc(data,callback)
    self:sendReq("badge.badge.sbattle",data,callback)
end

function socketHelper:medalStartRaidForAc(data,callback)
    self:sendReq("badge.badge.sraid",data,callback)
end

function socketHelper:useMedalProp(propId,num,callback)
    self:sendReq("badge.badge.useexpro",{id=propId,n=num},callback)
end

-- 徽章批量分解
-- elist：装备列表
function socketHelper:medalBulkSale(clist,callback)
    self:sendReq("badge.badge.bathdefragment",{q=clist},callback)
end
---------------------------------------------------------------------
-- 感恩节拼图_刷新
function socketHelper:gejpt_refresh(callback)
    self:sendReq("active.gejpt.refresh",{},callback)
end

-- 军团折扣商店__刷新
function socketHelper:jtzksd_refresh(callback)
    self:sendReq("active.jtzksd.refresh",{},callback)
end


-- 节日花朵_刷新
function socketHelper:jrhd_refresh(callback)
    self:sendReq("active.jrhd.refresh",{},callback)
end

-- 节日花朵_任务列表
function socketHelper:jrhd_tasklist(callback)
    self:sendReq("active.jrhd.tasklist",{},callback)
end

-- 节日花朵_排行榜
function socketHelper:jrhd_rankingList(callback)
    self:sendReq("active.jrhd.rankingList",{},callback)
end

-- 节日花朵_花朵涂色
function socketHelper:jrhd_sflowers(callback)
    self:sendReq("active.jrhd.sflowers",{},callback)
end

-- 节日花朵_捐献积分记录
function socketHelper:jrhd_getReportLog(callback)
    self:sendReq("active.jrhd.getReportLog",{},callback)
end

-- 节日花朵_排行榜奖励
function socketHelper:jrhd_rankingReward(ranking,callback)
    self:sendReq("active.jrhd.rankingReward",{ranking=ranking},callback)
end

-- 节日花朵_领取任务奖励
function socketHelper:jrhd_treward(tid1,tid2,callback)
    self:sendReq("active.jrhd.treward",{tid1=tid1,tid2=tid2},callback)
end

-- 节日花朵_领取军团共享奖励
function socketHelper:jrhd_sharerwd(callback)
    self:sendReq("active.jrhd.sharerwd",{},callback)
end

-- 马力全开__刷新
function socketHelper:mlqk_refresh(callback)
    self:sendReq("active.mlqk.refresh",{},callback)
end

-- 军团折扣商店__领奖
function socketHelper:jtzksd_reward(id,callback)
    self:sendReq("active.jtzksd.reward",{id=id},callback)
end

-- 军团折扣商店__购买
function socketHelper:jtzksd_shop(sid,bid,dst,callback)
    self:sendReq("active.jtzksd.shop",{sid=sid,bid=bid,dst=dst},callback)
end

-- 感恩节拼图_签到
function socketHelper:gejpt_sign(callback)
    self:sendReq("active.gejpt.sign",{},callback)
end

-- 感恩节拼图_任务奖励
function socketHelper:gejpt_treward(i,tid,callback)
    self:sendReq("active.gejpt.treward",{i=i,tid=tid},callback)
end

-- 感恩节拼图_购买碎片
function socketHelper:gejpt_buy(i,num,callback)
    self:sendReq("active.gejpt.buy",{i=i,num=num},callback)
end

-- 感恩节拼图_合成图片
function socketHelper:gejpt_montage(callback)
    self:sendReq("active.gejpt.montage",{},callback)
end

-- 感恩节拼图_兑换积分
function socketHelper:gejpt_exscore(i,num,callback)
    self:sendReq("active.gejpt.exscore",{i=i,num=num},callback)
end

-- 感恩节拼图_兑换拼图碎片
function socketHelper:gejpt_expic(i,num,callback)
    self:sendReq("active.gejpt.expic",{i=i,num=num},callback)
end-- 马力全开__领奖
function socketHelper:mlqk_reward(id,callback)
    self:sendReq("active.mlqk.reward",{id=id},callback)
end

-- 马力全开__购买
function socketHelper:mlqk_shop(bid,num,dst,callback)
    self:sendReq("active.mlqk.shop",{bid=bid,num=num,dst=dst},callback)
end



-----------------------------------------------------------
-- 幸运锦鲤_刷新
function socketHelper:xyjl_refresh(callback)
    self:sendReq("active.xyjl.refresh",{},callback)
end

-- 幸运锦鲤_领取任务奖励
function socketHelper:xyjl_treward(tid,callback)
    self:sendReq("active.xyjl.treward",{tid=tid},callback)
end

-- 幸运锦鲤_参与锦鲤抽奖
function socketHelper:xyjl_join(callback)
    self:sendReq("active.xyjl.join",{},callback)
end
-- 系统抽奖记录
-- 1 将领：时间，普通招募/精锐招募/连续招募，奖励。
-- 2 超级装备：时间，普通研制单次/多次/高级研制单次/多次，奖励。
-- 3 幸运币：时间，普通探宝/高级探宝，奖励。
-- 4 海兵方阵：时间，普通招募/高级招募单次/多次，奖励。
-- 5 飞机技能：时间，普通招募单次/多次/高级招募单次/多次。
-- 6 装备研究所 时间，单多次 ，奖励。
-- 7 战术组件：时间，普通招募单次/多次/高级招募单次/多次。
-- 11 将领副官抽奖
-- 12 火焰岛兑换材料
-- 13 副官轮盘抽奖
-- 14 飞艇抽奖
function socketHelper:lotterylog_log_get(id,callback)
    self:sendReq("lotterylog.log.get",{id=id},callback)
end

-- 伟大航线 初始化
function socketHelper:greatRouteInit(callback)
    self:sendReq("greatroute.get",{},callback)
end

-- 伟大航线 报名
function socketHelper:greatRouteSign(callback)
    self:sendReq("greatroute.set.apply",{},callback)
end

-- 伟大航线 设置部队
function socketHelper:greatRouteSaveTroops(callback,fleetinfo,hero,equip,plane,heroList,sequipSkill,at)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,heroList=heroList,sequipSkill=sequipSkill,at=at}
    tb=GF_reqAddTroops(tb,G_FIGHT_TYPE_WDHX)
    self:sendReq("greatroute.set.troops",tb,callback)
end

-- 伟大航线 购买行动点数
function socketHelper:greatRouteBuyActionPoint(callback,cost)
    self:sendReq("greatroute.set.buyAcPoint",{cost=cost},callback)
end

-- 伟大航线 获取入侵者列表
function socketHelper:greatRouteInvaderList(callback,landId)
    self:sendReq("greatroute.map.invaderList",{fortId=landId},callback)
end

-- 伟大航线 据点探索
function socketHelper:greatRouteExplore(callback,landId,landType,pass,score,portCost)
    self:sendReq("greatroute.map.explore"..landType,{fortId=landId,pass=pass,score=score,portCost=portCost},callback)
end

-- 伟大航线 地图数据
function socketHelper:greatRouteMapGet(callback)
    self:sendReq("greatroute.map.get",{},callback)
end

-- 伟大航线 矿点检测
function socketHelper:greatRouteFolt(callback,landId)
    self:sendReq("greatroute.map.check",{fortId=landId},callback)
end

-- 伟大航线 攻击入侵者
function socketHelper:greatRouteAttackInvader(callback,landId)
    self:sendReq("greatroute.map.attackInvader",{fortId=landId},callback)
end

-- 伟大航线 商店兑换
function socketHelper:greatRouteShopBuy(callback,item,num,cost)
    self:sendReq("greatroute.set.shop",{item=item,num=num,cost=cost},callback)
end

-- 伟大航线 检测是否刷新入侵者
function socketHelper:greatRouteCheckInvader(landId,callback)
    self:sendReq("greatroute.map.check",{fortId=landId},callback)
end

-- 伟大航线 商定初始化
function socketHelper:greatRouteShopInit(callback)
    self:sendReq("greatroute.get.shop",{},callback)
end

-- 充值团购__刷新
function socketHelper:cztg_refresh(callback)
    self:sendReq("active.cztg.refresh",{},callback)
end

-- 充值团购__领奖
function socketHelper:cztg_sreward(page,id,tid,callback)
    self:sendReq("active.cztg.sreward",{page=page,id=id,tid=tid},callback)
end

-- VIP狂欢_刷新
function socketHelper:vipkh_refresh(callback)
    self:sendReq("active.vipkh.refresh",{},callback)
end

-- VIP狂欢_商店
function socketHelper:vipkh_shop(sid,id,num,callback)
    self:sendReq("active.vipkh.shop",{sid=sid,id=id,num=num},callback)
end



-- 抽奖记录_消消乐
function socketHelper:active_wanshengjiedazuozhan(callback)
    self:sendReq("active.wanshengjiedazuozhan",{action=3},callback)
end

-- 抽奖记录_名将搜索
function socketHelper:active_twohero(callback)
    self:sendReq("active.twohero",{action="log"},callback)
end

-- 抽奖记录_战舰拉霸
function socketHelper:soltmachine3(callback)
    self:sendReq("active.soltmachine3",{free=0,num=1,act="log"},callback)
end

-- 抽奖记录_战舰嘉年华
function socketHelper:active_jianianhua(callback)
    self:sendReq("active.jianianhua",{dtype=0},callback)
end

-- 抽奖记录_配件嘉年华
function socketHelper:active_pjjnh(callback)
    self:sendReq("active.pjjnh",{aname="pjjnh",action="log"},callback)
end

-- 抽奖记录_配件探索
function socketHelper:active_equipsearch(callback)
    self:sendReq("active.equipsearch",{action=6},callback)
end

-- -- 抽奖记录_福利特的秘密
function socketHelper:active_equipsearchii(callback)
    self:sendReq("active.equipsearchii",{action=4},callback)
end

-- 抽奖记录_大国重器
function socketHelper:active_stormrocket(callback)
    self:sendReq("active.stormrocket",{action=4},callback)
end

-- 抽奖记录_大洋之战
function socketHelper:active_moscowgamblinggai(callback)
    self:sendReq("active.moscowgamblinggai",{action=3},callback)
end

-- 抽奖记录_共和国之辉
function socketHelper:active_republichui(callback)
    self:sendReq("active.republichui",{action="log"},callback)
end

-----------------------------------------------------------
-- 圣诞日历__刷新
function socketHelper:sdrl_refresh(callback)
    self:sendReq("active.sdrl.refresh",{},callback)
end

-- 圣诞日历__签到
function socketHelper:sdrl_signin(day,callback)
    self:sendReq("active.sdrl.signin",{day=day},callback)
end

-- 圣诞日历__购买
function socketHelper:sdrl_buy(num,callback)
    self:sendReq("active.sdrl.buy",{num=num},callback)
end

-- 圣诞日历__领取
function socketHelper:sdrl_prize(num,callback)
    self:sendReq("active.sdrl.prize",{num=num},callback)
end

-- 圣诞日历__补兑
function socketHelper:sdrl_bsign(callback)
    self:sendReq("active.sdrl.bsign",{},callback)
end

-- 圣诞日历__兑换
function socketHelper:sdrl_exchange(num,callback)
    self:sendReq("active.sdrl.exchange",{num=num},callback)
end

-- 圣诞日历__兑换记录
function socketHelper:sdrl_getReportLog(callback)
    self:sendReq("active.sdrl.getReportLog",{},callback)
end

-- 圣诞日历__商店
function socketHelper:sdrl_shop(id,type,num,callback)
    self:sendReq("active.sdrl.shop",{id=id,type=type,num=num},callback)
end

-- 圣诞日历__进度奖励
function socketHelper:sdrl_box(id,callback)
    self:sendReq("active.sdrl.box",{id=id},callback)
end
-- 礼炮轰鸣_刷新
function socketHelper:lphm_refresh(callback)
    self:sendReq("active.lphm.refresh",{},callback)
end

-- 礼炮轰鸣_抽奖
function socketHelper:lphm_lottery(num,callback)
    self:sendReq("active.lphm.lottery",{num=num},callback)
end

-- 礼炮轰鸣_抽奖记录
function socketHelper:lphm_getReportLog(callback)
    self:sendReq("active.lphm.getReportLog",{},callback)
end

-- 礼炮轰鸣_购买礼包
function socketHelper:lphm_buygift(callback)
    self:sendReq("active.lphm.buygift",{},callback)
end

-- 礼炮轰鸣_军团投积分
function socketHelper:lphm_inputscore(id,score,callback)
    self:sendReq("active.lphm.inputscore",{id=id,score=score},callback)
end

-- 礼炮轰鸣_许愿袋物品记录
function socketHelper:lphm_getdetails(callback)
    self:sendReq("active.lphm.getdetails",{},callback)
end

-- 礼炮轰鸣_领取许愿袋奖励
function socketHelper:lphm_areward(callback)
    self:sendReq("active.lphm.areward",{},callback)
end

-----------------------------------------------------------
-- 反钻金库_刷新
function socketHelper:fzjk_refresh(callback)
    self:sendReq("active.fzjk.refresh",{},callback)
end

-- 反钻金库_提取
function socketHelper:fzjk_pick(callback)
    self:sendReq("active.fzjk.pick",{},callback)
end--获取国土保卫战数据
function socketHelper:getInvaderData(callback)
    self:sendReq("invasion.get",{},callback)
end

--领取国土保卫战击杀奖励  stall 奖励档位
function socketHelper:getInvaderKilledReward(stall,callback)
    self:sendReq("invasion.get.killedReward",{stall=stall},callback)
end

-- 入侵军小地图
function socketHelper:invaderMiniMap(callback)
    self:sendReq("invasion.get.minimap",{},callback)
end

-- 根据难度搜索入侵军
function socketHelper:searchInvaderByDifficult(x,y,grade,callback)
    local params = {x=x,y=y}
    if grade and grade > 0 then
        params.grade=grade
    end
    self:sendReq("invasion.get.search",params,callback)
end

-- 获取入侵军当前信息以及兵力情况
function socketHelper:getInvaderInfo(mid,callback)
    self:sendReq("invasion.get.invader",{invaderId=mid},callback)
end

--获取入侵军军团和个人排行榜信息
function socketHelper:getInvaderRank(aid,callback)
    self:sendReq("invasion.get.rankingList",{aid=aid},callback)
end


--开始攻打入侵军
--param invaderId: 入侵军id,对应的是地图数据第七位
--param targetid: 进攻的坐标
--param fleetinfo: 出战的部队
--param callback: 回调
--param hero: 出战将领
function socketHelper:invaderStartBattle(invaderId,targetid,fleetinfo,callback,hero,equip,planePos,sequipSkill,at)
    local params={invaderId=invaderId,targetid=targetid,fleetinfo=fleetinfo,hero=hero,equip=equip,sequipSkill=sequipSkill,at=at}
    if planePos then
        params.plane=planePos
    end
    params=GF_reqAddTroops(params, G_FIGHT_TYPE_KD)
    self:sendReq("troop.attack.invader",params,callback)
end

--获取入侵军悬赏榜
function socketHelper:getInvaderWanted(callback)
    self:sendReq("invasion.get.wantedList",{},callback)
end
-----------------------------------------------------------
-- 铂金宝藏__刷新
function socketHelper:bjbz_refresh(callback)
    self:sendReq("active.bjbz.refresh",{},callback)
end


-----------------------------------------------------------
-- 首冲重制_刷新
function socketHelper:sccz_refresh(callback)
    self:sendReq("active.sccz.refresh",{},callback)
end

-- 首冲重制_商店
function socketHelper:sccz_shop(bid,num,callback)
    self:sendReq("active.sccz.shop",{bid=bid,num=num,},callback)
end

-- 首充重制_记录
function socketHelper:sccz_getReportLog(callback)
    self:sendReq("active.sccz.getReportLog",{},callback)
end

-- 军团科技获取加锁解锁
function socketHelper:alliance_setkjlock(lock,sid,callback)
    self:sendReq("alliance.setkjlock",{lock=lock,sid=sid},callback)
end

-- 铂金宝藏__领奖(任务)
function socketHelper:bjbz_reward(id,callback)
    self:sendReq("active.bjbz.reward",{id=id},callback)
end

-- 铂金宝藏__收集(抽奖)
function socketHelper:bjbz_lottery(num,callback)
    self:sendReq("active.bjbz.lottery",{num=num},callback)
end

-- 铂金宝藏__抽奖记录 
function socketHelper:bjbz_getReportLog(callback)
    self:sendReq("active.bjbz.getReportLog",{},callback)
end

-- 铂金宝藏__领奖(宝箱) 
function socketHelper:bjbz_box(id,callback)
    self:sendReq("active.bjbz.box",{id=id},callback)
end

-- 铂金宝藏__中奖名单 
function socketHelper:bjbz_luckyer(callback)
    self:sendReq("active.bjbz.luckyer",{},callback)
end

-- 铂金宝藏_领奖(宝藏奖) 
function socketHelper:bjbz_treasure(callback)
    self:sendReq("active.bjbz.treasure",{},callback)
end
-----------------------------------------------------------
-- 装备训练基金__刷新
function socketHelper:zbxljj_refresh(callback)
    self:sendReq("active.zbxljj.refresh",{},callback)
end

-- 装备训练基金__购买
function socketHelper:zbxljj_buy(bid,callback)
    self:sendReq("active.zbxljj.buy",{bid=bid},callback)
end

-- 装备训练基金__领奖
function socketHelper:zbxljj_reward(bid,page,callback)
    self:sendReq("active.zbxljj.reward",{bid=bid,page=page},callback)
end

-- 军火商人__刷新
function socketHelper:jhsr_refresh(callback)
    self:sendReq("active.jhsr.refresh",{},callback)
end

-- 军火商人__购买
function socketHelper:jhsr_shop(gid,sid,callback)
    self:sendReq("active.jhsr.shop",{gid=gid,sid=sid},callback)
end

-- 军火商人__刷新商店
function socketHelper:jhsr_refshop(type,callback)
    self:sendReq("active.jhsr.refshop",{type=type},callback)
end

-- 军火商人__领奖
function socketHelper:jhsr_reward(id,callback)
    self:sendReq("active.jhsr.reward",{id=id},callback)
end
-----------------------------------------------------------
-- 异星战略 初始化
function socketHelper:alienArmsInit(callback)
    self:sendReq("alien.alienarms.init",{},callback)
end

-- 异星战略 主干属性升级
function socketHelper:alienArmsUpgrade(callback,item,tid,index)
    self:sendReq("alien.alienarms.mupgrade",{item=item,tid=tid,index=index},callback)
end

-- 异星战略 分支属性镶嵌或替换
function socketHelper:alienArmsBranchEquip(callback,item,sid,index)
    self:sendReq("alien.alienarms.set",{item=item,sid=sid,index=index},callback)
end

-- 异星战略 卸下
function socketHelper:alienArmsBranchTakeOff(callback,item,index)
    self:sendReq("alien.alienarms.unset",{item=item,index=index},callback)
end

-- 异星战略 分支属性升级
function socketHelper:alienArmsBranchUpgrade(callback,item,sid)
    self:sendReq("alien.alienarms.brupgrade",{item=item,sid=sid},callback)
end

-- 异星战略 抽奖
function socketHelper:alienArmsLottery(callback,lType,act,cost)
    self:sendReq("alien.alienarms.lottery"..lType,{act=act,cost=cost},callback)
end

-- 异能塔 攻击关卡
function socketHelper:alienTowerAttack(callback,fleetinfo,hero,equip,plane,layer,diff,sequipSkill,at)
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,ly=layer,idx=diff,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_YNT)
    self:sendReq("alien.alienarms.battle",troopsTb,callback)
end

-- 异能塔 购买buff
function socketHelper:alienTowerBuyBuff(callback,index,layer,buffIdx)
    self:sendReq("alien.alienarms.exbuff",{i1=index,i2=buffIdx,ly=layer},callback)
end

-- 异能塔 领取免费宝箱
function socketHelper:alienTowerFreeBox(callback,idxs)
    self:sendReq("alien.alienarms.gift",{idxs=idxs},callback)
end

-- 异能塔 购买钻石宝箱
function socketHelper:alienTowerBuyGoldBox(callback,idxs,cost)
    self:sendReq("alien.alienarms.treasure",{idxs=idxs,cost=cost},callback)
end

-- 异能塔 扫荡
function socketHelper:alienTowerRaid(callback)
    self:sendReq("alien.alienarms.raid",{},callback)
end

-----------------------------------------------------------
-- 红色超级装备 突破
function socketHelper:redEquipBreak(callback,eid,usegem)
    self:sendReq("sequip.redequip.break",{eid=eid,usegem=usegem},callback)
end

-- 红色超级装备 升星
function socketHelper:redEquipRiseStar(callback,id,usegem)
    self:sendReq("sequip.redequip.levelup",{id=id,usegem=usegem},callback)
end

-- 红色超级装备 分解
function socketHelper:redEquipSale(callback,id)
    self:sendReq("sequip.redequip.resolve",{id=id},callback)
end

-- 红色超级装备 升级
function socketHelper:redEquipUpgrade(callback,id,usegem)
    self:sendReq("sequip.redequip.lvup",{id=id,usegem=usegem},callback)
end


--战术组件获取数据
function socketHelper:getTacticalData(callback)
    self:sendReq("component.get",{},callback)
end

--战术组件资源获取
function socketHelper:tacticalLottery(cmd,num,cost,callback)
    self:sendReq(cmd,{num=num,cost=cost},callback)
end

--战术组件芯片进阶(tPos 组件位编号  chipIndex 芯片编号)
function socketHelper:tacticalUpChip(tPos,chipIndex,callback)
    self:sendReq("component.set.evolveChip",{slot=tPos,chipSlot=chipIndex},callback)
end

--战术组件芯片碎片分解(fragmentId 芯片碎片配置ID, num 分解数量)
function socketHelper:tacticalSellChip(fragmentId,num,callback)
    self:sendReq("component.set.resolveFragment",{fid=fragmentId,num=num},callback)
end

--战术组件芯片激活(tPos 组件位编号  chipIndex 芯片编号)
function socketHelper:tacticalUnlockChip(tPos,chipIndex,callback)
    self:sendReq("component.set.unlockChip",{slot=tPos,chipSlot=chipIndex},callback)
end

--战术组件升级
function socketHelper:tacticalUpgradeLevel(callback)
    self:sendReq("component.set.upgrade",{},callback)
end

--战术组件升阶(tPos 组件位编号)
function socketHelper:tacticalUpgradeRank(tPos,callback)
    self:sendReq("component.set.upgradeStage",{slot=tPos},callback)
end

--战术组件升星(tPos 组件位编号)
function socketHelper:tacticalUpgradeStar(tPos,callback)
    self:sendReq("component.set.upgradeStar",{slot=tPos},callback)
end

--初始化战术组件探宝数据
function socketHelper:getTacticalLotteryData(callback)
    self:sendReq("component.treasure.init",{},callback)
end

--战术组件开始探宝
function socketHelper:tacticalStartLottery(tId,callback)
    self:sendReq("component.treasure.extask",{aid=tId},callback)
end

--战术组件结束探宝
function socketHelper:tacticalEndLottery(callback)
    self:sendReq("component.treasure.stop",{},callback)
end

--战术组件刷新探宝任务
function socketHelper:tacticalRefreshLotteryTask(callback)
    self:sendReq("component.treasure.reftask",{},callback)
end

--战术组件获取探宝事件列表
function socketHelper:getTacticalLotteryEvent(page,callback)
    self:sendReq("component.treasure.eventlist",{page=page},callback)
end

--战术组件获取探宝列表
function socketHelper:getTacticalLotteryList(callback)
    self:sendReq("component.treasure.getlist",{},callback)
end

--帮助探宝
function socketHelper:tacticalHelpLottery(taskId,shipId,callback)
    self:sendReq("component.treasure.xztask",{aid=shipId,tid=taskId},callback)
end

--结束帮助探宝
function socketHelper:tacticalEndHelpLottery(taskId,callback)
    self:sendReq("component.treasure.cancel",{tid=taskId},callback)
end

--获取同军团某人的探宝信息
function socketHelper:getTacticalLotteryInfo(taskId,callback)
    self:sendReq("component.treasure.viewtask",{tid=taskId},callback)
end

--领取探宝奖励
function socketHelper:getTacticalReward(taskId,doubleIndex,callback)
    self:sendReq("component.treasure.getrwd",{idx=taskId,d=doubleIndex},callback)
end

--领取协助探宝奖励
function socketHelper:getTacticalHelpReward(reIndex,callback)
    self:sendReq("component.treasure.xzrwd",{idx=reIndex},callback)
end

--领取行动点奖励
function socketHelper:getTacPointReward(reIndex,callback)
    self:sendReq("component.treasure.xdrwd",{idx=reIndex},callback)
end
-----------------------------------------------------------
-- 联络商船界面
function socketHelper:nhsc_llsc(callback)
    self:sendReq("active.nhsc.llsc",{},callback)
end

-- 联络商船界面领取任务奖励(包括购买礼包)
function socketHelper:nhsc_treward(tid,num,callback)
    self:sendReq("active.nhsc.treward",{tid=tid,num=num},callback)
end

-- 商船货物界面（第二个页签）
function socketHelper:nhsc_schw(callback)
    self:sendReq("active.nhsc.schw",{},callback)
end

-- 发起拼单
-- "idx": 2,//gdlist中的下标
-- "gid": 6//在idx组中的物品下标  服务端验证用
function socketHelper:nhsc_fqpd(idx,gid,callback)
    self:sendReq("active.nhsc.fqpd",{idx=idx,gid=gid},callback)
end

-- 参与拼单
-- "id": 10//拼单id
function socketHelper:nhsc_cypd(id,callback)
    self:sendReq("active.nhsc.cypd",{id=id},callback)
end

-- 完成拼单并领取奖励  1自己发的 2参与的拼单
function socketHelper:nhsc_lqpd(ty,callback)
    self:sendReq("active.nhsc.lqpd",{ty=ty},callback)
end

-- 拼单加速
-- "g": 1,//消耗的钻石
-- "ty": 1// 1自己发起的 2参与的
function socketHelper:nhsc_jspd(g,ty,callback)
    self:sendReq("active.nhsc.jspd",{g=g,ty=ty},callback)
end

-- 刷新货物单  1免费 0消耗钻石  优先免费
function socketHelper:nhsc_sxpd(free,callback)
    self:sendReq("active.nhsc.sxpd",{free=free},callback)
end

-- 刷新可参与拼单列表
function socketHelper:nhsc_refresh(callback)
    self:sendReq("active.nhsc.refresh",{},callback)
end

-- 情感见证__刷新
function socketHelper:qgjz_refresh(callback)
    self:sendReq("active.qgjz.refresh",{},callback)
end

-- 情感见证__购买
function socketHelper:qgjz_shop(num,gid,callback)
    self:sendReq("active.qgjz.shop",{num=num,gid=gid},callback)
end

-- 情感见证__赠送
function socketHelper:qgjz_give(num,uid,callback)
    self:sendReq("active.qgjz.give",{num=num,uid=uid},callback)
end

-- 情感见证_赠送(收到)玫瑰奖励
function socketHelper:qgjz_greward(num,type,callback)
    self:sendReq("active.qgjz.greward",{num=num,type=type},callback)
end

-- 情感见证__记录
function socketHelper:qgjz_getReportLog(callback)
    self:sendReq("active.qgjz.getReportLog",{},callback)
end

-- 情感见证__积分领奖
function socketHelper:qgjz_sreward(sid,callback)
    self:sendReq("active.qgjz.sreward",{sid=sid},callback)
end

-- 自由市场_刷新
function socketHelper:zysc_refresh(callback)
    self:sendReq("active.zysc.refresh",{},callback)
end
-- 自由市场_ 领奖
function socketHelper:zysc_reward(pl,num,callback)
    self:sendReq("active.zysc.reward",{pl=pl,num=num},callback)
end
-- 自由市场_抽奖
function socketHelper:zysc_lottery(free,num,pl,callback)
    self:sendReq("active.zysc.lottery",{free=free,num=num,pl=pl},callback)
end
-- 自由市场_ 抽奖记录
function socketHelper:zysc_getReportLog(pl,callback)
    self:sendReq("active.zysc.getReportLog",{pl=pl},callback)
end

-- 欢乐对对碰_ 刷新
function socketHelper:hlddp_refresh(callback)
    self:sendReq("active.hlddp.refresh",{},callback)
end
-- 欢乐对对碰_ 领奖
function socketHelper:hlddp_reward(tid,num,callback)
    self:sendReq("active.hlddp.reward",{tid=tid,num=num},callback)
end
-- 欢乐对对碰_ 兑换
function socketHelper:hlddp_exchange(tp1,tp2,num1,num2,m,callback)
    self:sendReq("active.hlddp.exchange",{tp1=tp1,tp2=tp2,num1=num1,num2=num2,m=m,},callback)
end
-- 欢乐对对碰_ 记录
function socketHelper:hlddp_getReportLog(tp,callback)
    self:sendReq("active.hlddp.getReportLog",{tp=tp},callback)
end

--军团锦标赛获取服内数据接口
function socketHelper:championshipWarGet(callback,waiting)
    print("军团锦标赛获取服内数据接口\n")
    self:sendReq("alliancechampion.shipswar.get",{},callback,waiting)
end

--军团锦标赛个人战挑战接口
--defender：关卡难易程度
function socketHelper:championshipWarPersonalBattle(fleetinfo,hero,equip,plane,aitroops,defender,callback,autoFlag)
    print("军团锦标赛个人战挑战接口\n")
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,at=aitroops,defender=defender,auto=autoFlag}
    troopsTb=GF_reqAddTroops(troopsTb,G_FIGHT_TYPE_JTJBSGRS)
    self:sendReq("alliancechampion.shipswar.battle",troopsTb,callback)
end

--军团锦标赛个人战选择属性接口
--@selectIndex: 选择的属性下标索引
function socketHelper:championshipWarPersonalSelectProperty(selectIndex,callback,pageIndex)
    print("军官锦标赛个人战选择属性接口\n")
    self:sendReq("alliancechampion.shipswar.checkbuff",{method=selectIndex, page=pageIndex},callback)
end

--军团锦标赛个人战购买带兵量和重置关卡接口
--@typeNum: 1 购买带兵量, 2 购买攻击次数（重置关卡）
function socketHelper:championshipWarPersonalBuyBuff(typeNum,callback)
    print("军团锦标赛个人战购买带兵量和重置关卡接口\n")
    self:sendReq("alliancechampion.shipswar.buybuff",{method=typeNum},callback)
end

--军团锦标赛军团战报名设置部队接口
function socketHelper:championshipWarSetTroops(fleetinfo,hero,equip,plane,aitroops,callback,sequipSkill)
    print("军团锦标赛军团战报名设置部队接口\n")
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,at=aitroops,sequipSkill=sequipSkill}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_JTJBS)
    self:sendReq("alliancechampion.shipswar.setinfo",troopsTb,callback)
end

--军团锦标赛商店购买接口
function socketHelper:championshipWarShopBuy(method, id, shop, callback)
    print("军团锦标赛商店购买接口\n")
    self:sendReq("alliancechampion.shipswar.shopbuy",{method = method, id = id, shop = shop}, callback)
end

--军团锦标赛商店购买接口(整合后)
function socketHelper:championshipWarShopBuyNew(method, id, shop, num,callback)
    print("整合后军团锦标赛商店购买接口\n")
    self:sendReq("alliancechampion.shipswar.shopbuynew",{method = method, id = id, shop = shop,num=num}, callback)
end

--军团锦标赛个人战通关排行榜接口
function socketHelper:championshipWarRankList(callback)
    print("军团锦标赛个人战通关排行榜接口\n")
    self:sendReq("alliancechampion.shipswar.ranklist",{},callback)
end

--军团锦标赛个人战扫荡接口
function socketHelper:championshipWarRaid(tid,defender,callback)
    print("军团锦标赛个人战扫荡接口\n")
    self:sendReq("alliancechampion.shipswar.raid",{tid=tid,defender=defender},callback)
end

--军团锦标赛军团战对阵列表
function socketHelper:championshipWarScheduleGet(callback,waitingFlag)
    print("军团锦标赛军团战对阵列表\n")
    self:sendReq("alliancechampion.alliancewar.schedule",{},callback,waitingFlag)
end

--军团锦标赛拉取战报接口
function socketHelper:championshipWarReport(method,rid,round,zaid1,zaid2,callback)
    print("军团锦标赛拉取战报接口\n")
    self:sendReq("alliancechampion.alliancewar.report",{method=method,rid=rid,round=round,zaid1=zaid1,zaid2=zaid2},callback)
end

--军团锦标赛领取军团结算奖励
function socketHelper:championshipWarRankReward(rank,callback)
    print("军团锦标赛领取军团结算奖励\n")
    self:sendReq("alliancechampion.alliancewar.rankreward",{rank=rank},callback)
end

--军团锦标赛军团排行接口
function socketHelper:championshipWarAllianceRankRequest(callback)
    print("军团锦标赛军团排行接口\n")
    self:sendReq("alliancechampion.alliancewar.ranklist",{},callback)
end

-- 徽章打捞__刷新
function socketHelper:hzdl_refresh(callback)
    self:sendReq("active.hzdl.refresh",{},callback)
end
-- 徽章打捞__抽奖
function socketHelper:hzdl_lottery(num,callback)
    self:sendReq("active.hzdl.lottery",{num=num},callback)
end
-- 徽章打捞__商店
function socketHelper:hzdl_shop(id,num,callback)
    self:sendReq("active.hzdl.shop",{num=num,id=id},callback)
end
-- 徽章打捞__记录
function socketHelper:hzdl_getReportLog(callback)
    self:sendReq("active.hzdl.getReportLog",{},callback)
end
-- 徽章打捞__刷新奖池
function socketHelper:hzdl_refpool(callback)
    self:sendReq("active.hzdl.refpool",{},callback)
end
-- 徽章打捞__切换祝福
function socketHelper:hzdl_luck(tid,callback)
    self:sendReq("active.hzdl.luck",{tid=tid},callback)
end
-- 徽章打捞__兑换
function socketHelper:hzdl_exchange(id,num,callback)
    self:sendReq("active.hzdl.exchange",{id=id,num=num},callback)
end

--获取基地皮肤初始化数据
function socketHelper:baseSkinInitRequest(callback)
    print("获取基地皮肤初始化数据\n")
    self:sendReq("baseskin.get",{},callback)
end

--获取基地皮肤初始化数据
function socketHelper:baseSkinChangeRequest(skinId,callback)
    print("获取基地皮肤初始化数据\n")
    self:sendReq("baseskin.set",{skinId=skinId},callback)
end
-- 红色超级装备 抽奖
function socketHelper:redEquipLottery(callback,action,num,cost,free)
    self:sendReq("sequip.redequip.lottery"..action,{num=num,cost=cost,free=free},callback)
end

-- 红色超级装备 科技升级
function socketHelper:redEquipTechUpgrade(callback,class,techId)
    self:sendReq("sequip.redequip.techup",{m=class,idx=techId},callback)
end

-- 红色超级装备 科技树技能保存
function socketHelper:redEquipTechSkillSave(callback,skillId)
    self:sendReq("sequip.redequip.learnskill",{s=skillId,},callback)
end

-- 红色超级装备 科技树技能重置
function socketHelper:redEquipTechSkillReset(callback,usegem)
    self:sendReq("sequip.redequip.resetskill",{usegem=usegem},callback)
end

-- 神秘拍卖__刷新
function socketHelper:smpm_refresh(callback)
    self:sendReq("active.smpm.refresh",{},callback)
end
-- 神秘拍卖__稀有（第一页）
function socketHelper:smpm_auction(num,callback)
    self:sendReq("active.smpm.auction",{num=num},callback)
end
-- 神秘拍卖__精品（第2页）
function socketHelper:smpm_rob(id,callback)
    self:sendReq("active.smpm.rob",{id=id},callback)
end
-- 神秘商店__精品拍卖记录
function socketHelper:smpm_getReportLog(callback)
    self:sendReq("active.smpm.getReportLog",{},callback)
end
-- 神秘拍卖__一口价 
function socketHelper:smpm_buy(id,callback)
    self:sendReq("active.smpm.buy",{id=id},callback)
end
-- 神秘拍卖__资金撤回
function socketHelper:smpm_revoke(id,callback)
    self:sendReq("active.smpm.revoke",{id=id},callback)
end

-- 循环礼包__刷新
function socketHelper:xhlb_refresh(callback)
    self:sendReq("active.xhlb.refresh",{},callback)
end

-- 循环礼包__购买
function socketHelper:xhlb_shop(gid,num,callback)
    self:sendReq("active.xhlb.shop",{gid=gid,num=num},callback)
end

-- 循环礼包__购买记录
function socketHelper:xhlb_getReportLog(callback)
    self:sendReq("active.xhlb.getReportLog",{},callback)
end

-- 邮件奖励一键领取
function socketHelper:emailRewardOneKey(callback)
    self:sendReq("mail.allreward",{},callback)
end

-- 游戏中心 初始化
function socketHelper:miniGameInit(callback)
    self:sendReq("minigame.get",{},callback)
end

-- 游戏中心 开始游戏
function socketHelper:miniGameStart(callback,gameId)
    self:sendReq("minigame.game.start",{gameId=gameId},callback)
end

-- 游戏中心 购买游戏次数
function socketHelper:miniGameBuyTimes(callback,gameId,costGems)
    self:sendReq("minigame.game.buy",{gameId=gameId,costGems=costGems},callback)
end

-- 游戏中心 游戏结果发给后端
function socketHelper:miniGameOver(callback,gameId,target,achievement)
    self:sendReq("minigame.game.over",{gameId=gameId,target=target,achievement=achievement},callback)
end

-- 游戏中心 领取成就任务奖励
function socketHelper:miniGameTaskReward(callback,gameId,taskId,achieveId)
    self:sendReq("minigame.game.reward",{gameId=gameId,taskId=taskId,achieveId=achieveId},callback)
end

-- 皮肤拍卖_刷新
function socketHelper:pfzm_refresh(callback)
    self:sendReq("active.pfzm.refresh",{},callback)
end
-- 皮肤专卖_ 购买
function socketHelper:pfzm_shop(id,num,callback)
    self:sendReq("active.pfzm.shop",{id=id,num=num},callback)
end
-- 皮肤专卖_ 兑换
function socketHelper:pfzm_exchange(id,num,callback)
    self:sendReq("active.pfzm.exchange",{id=id,num=num},callback)
end
-- 皮肤专卖_ 购买记录
function socketHelper:pfzm_getReportLog(callback)
    self:sendReq("active.pfzm.getReportLog",{},callback)
end
-- 天天基金采集日志
function socketHelper:dailyactive_ttjj(callback)
    self:sendReq("dailyactive.ttjj",{},callback)
end

-- 能量工厂__ 刷新
function socketHelper:nlgc_refresh(callback)
    self:sendReq("active.nlgc.refresh",{},callback)
end

-- 能量工厂__领奖 
function socketHelper:nlgc_reward(id,num,callback)
    self:sendReq("active.nlgc.reward",{id=id,num=num},callback)
end
-- 能量工厂__ 商店 
function socketHelper:nlgc_shop(gid,enery,callback)
    self:sendReq("active.nlgc.shop",{gid=gid,enery=enery},callback)
end

-- 紧急召回_刷新
function socketHelper:jjzz_refresh(callback)
    self:sendReq("active.jjzz.refresh",{},callback)
end
-- 紧急召回_切换将领
function socketHelper:jjzz_change(k1,k2,callback)
    self:sendReq("active.jjzz.change",{k1=k1,k2=k2},callback)
end
-- 紧急召回_抽奖
function socketHelper:jjzz_lottery(num,callback)
    self:sendReq("active.jjzz.lottery",{num=num},callback)
end
-- 紧急召回_抽奖记录
function socketHelper:jjzz_getReportLog(callback)
    self:sendReq("active.jjzz.getReportLog",{},callback)
end

--玩法整合中 招募全部免费海兵方阵
function socketHelper:playArmorLottery(callback)
    local auto
    if armorMatrixVoApi:getAutoKey() == 1 then
        auto = 1
    end
    self:sendReq("funmerge.integration.armorlottery",{auto=auto},callback)
end

--玩法整合中 军事演习多次攻击 花费钻石自动购买挑战次数
function socketHelper:playMilitaryBattle(rank,buynum,callback)
    local params = {rank=rank, p=1, buynum=buynum}
    self:sendReq("funmerge.integration.milisweep",params,callback)
end

--玩法整合中 远征军扫荡（自动重置扫荡）
function socketHelper:playExpeditionBattle(callback)
    self:sendReq("funmerge.integration.expedraid",{},callback)
end

--玩法整合中 补给线扫荡（autoReset==1自动重置扫荡 autoBuy==1自动购买体力）
function socketHelper:playAccessoryBattle(autoReset,autoBuy,stpass,etpass,callback)
    self:sendReq("funmerge.integration.echraid",{r=autoReset,b=autoBuy,stpass=stpass,etpass=etpass},callback)
end

--玩法整合中 关卡扫荡（自动重置扫荡）
function socketHelper:playChallengeBattle(data,callback)
    self:sendReq("funmerge.integration.chraid",data,callback)
end

--玩法整合中 剧情战役扫荡（自动重置扫荡）
function socketHelper:playEliteBattle(data,callback)
    self:sendReq("funmerge.integration.schraid",data,callback)
end

--玩法整合中 装备探索扫荡（自动重置扫荡）
function socketHelper:playExploreBattle(data,callback)
    self:sendReq("funmerge.integration.hchraid",data,callback)
end

--玩法整合中 徽章副本扫荡（自动购买扫荡次数）
function socketHelper:playMedalBattle(data,callback)
    self:sendReq("funmerge.integration.badgeraid",data,callback)
end

--玩法整合中 异能塔扫荡（autoBuy==1自动花费钻石购买奖励宝箱, stLayer==开始层数, etLayer==结束层数）
function socketHelper:playAlienTowerBattle(autoBuy,stLayer,etLayer,callback)
    self:sendReq("funmerge.integration.alienarms",{usegem=autoBuy,ly1=stLayer,ly2=etLayer},callback)
end

-- 欢庆五一_刷新
function socketHelper:hqwy_refresh(callback)
    self:sendReq("active.hqwy.refresh",{},callback)
end

-- 欢庆五一_兑换
function socketHelper:hqwy_exchange(callback)
    self:sendReq("active.hqwy.exchange",{},callback)
end
-- 欢乐五一__领奖
function socketHelper:hqwy_reward(day,num,type,callback)
    self:sendReq("active.hqwy.reward",{day=day,num=num,type=type},callback)
end
-- 橙武大放送__刷新
function socketHelper:cwdfs_refresh(callback)
    self:sendReq("active.cwdfs.refresh",{},callback)
end
-- 橙武大放送__领奖
function socketHelper:cwdfs_reward(id,callback)
    self:sendReq("active.cwdfs.reward",{id=id},callback)
end
-- 橙武大放送__充能
function socketHelper:cwdfs_enery(id,tp,callback)
    self:sendReq("active.cwdfs.enery",{id=id,tp=tp},callback)
end
-- 橙武大放送__充能记录
function socketHelper:cwdfs_getReportLog(callback)
    self:sendReq("active.cwdfs.getReportLog",{},callback)
end

-- 荣耀密令_刷新
function socketHelper:ryml_refresh(callback)
    self:sendReq("active.ryml.refresh",{},callback)
end

-- 荣耀密令_获奖记录
function socketHelper:ryml_getReportLog(callback)
    self:sendReq("active.ryml.getReportLog",{},callback)
end

-- 荣耀密令_购买积分
function socketHelper:ryml_buy(id,num,callback)
    self:sendReq("active.ryml.buy",{id=id,num=num},callback)
end


-- 芯片兑换__分解
function socketHelper:xpdh_resolve(aid,cfgIndex,rnum,cost,callback)
    self:sendReq("active.xpdh.resolve",{aid=aid,idx=cfgIndex, num=rnum, cost=cost},callback)
end

-- 芯片兑换__合成
function socketHelper:xpdh_exchange(cfgIndex,enum,callback)
    self:sendReq("active.xpdh.exchange",{idx=cfgIndex, num=enum},callback)
end

-- 芯片兑换__刷新数据
function socketHelper:xpdh_refresh(callback)
    self:sendReq("active.xpdh.refresh",{},callback)
end

--邮件设置已读  战报返回战报数据
function socketHelper:readSharedReport(type,eid,uid,callback)
    self:sendReq("mail.newread",{type=type,eid=eid,uid=uid},callback)
end

--战机过载数据获取
function socketHelper:planeOLGet(callback)
    self:sendReq("plane.overload.init",{},callback)
end
--战机过载抽奖
function socketHelper:planeOLLottery(cmd,act,cost,callback)
    self:sendReq(cmd,{act=act,cost=cost},callback)
end
--战机过载零件碎片合成并装配
function socketHelper:planeOLPartFCompose(partFragmentId,callback)
    self:sendReq("plane.overload.comp",{fid=partFragmentId},callback)
end
--战机过载零件碎片合成并装配
function socketHelper:planeOLPartFComposeAndPosed(partFragmentId,posIndex,callback)
    self:sendReq("plane.overload.comset",{fid=partFragmentId, pos=posIndex},callback)
end
--战机过载零件锁定/解锁 lockFlag 1锁定 0解锁
function socketHelper:planeOLPartLock(partId,lockFlag,callback)
    self:sendReq("plane.overload.lockp",{cid=partId,s=lockFlag},callback)
end
--战机过载零件装配
function socketHelper:planeOLPartPosed(partId,posIndex,callback)
    self:sendReq("plane.overload.set",{cid=partId, p=posIndex},callback)
end
--战机过载零件一键装配
function socketHelper:planeOLPartPosedOneKey(callback)
    self:sendReq("plane.overload.easyset",{},callback)
end
--战机过载零件分解
function socketHelper:planeOLPartDecompose(partId,callback)
    self:sendReq("plane.overload.decp",{cid=partId},callback)
end
--战机过载零件一键分解
function socketHelper:planeOLPartDecomposeOneKey(partQualityTb,callback)
    self:sendReq("plane.overload.easydecp",{q=partQualityTb},callback)
end
--战机过载零件碎片分解
function socketHelper:planeOLPFDecompose(pfId,num,callback)
    self:sendReq("plane.overload.decf",{fid=pfId,num=num},callback)
end
--战机过载零件碎片一键分解
function socketHelper:planeOLPFDecomposeOneKey(pFQualityTb,callback)
    self:sendReq("plane.overload.easydecf",{q=pFQualityTb},callback)
end
--战机过载零件升级
function socketHelper:planeOLPartUpLv(partId,callback)
    self:sendReq("plane.overload.levelup",{cid=partId},callback)
end
--战机过载零件强化
function socketHelper:planeOLPartUpRank(partId,callback)
    self:sendReq("plane.overload.updatepj",{cid=partId},callback)
end
--战机过载零件突破
function socketHelper:planeOLPartEvolution(partId,callback)
    self:sendReq("plane.overload.pbreak",{cid=partId},callback)
end
--战机过载装置配置
function socketHelper:planeOLDevicePosed(deviceId,posIndex,placeIndex,callback)
    self:sendReq("plane.overload.setg",{gid=deviceId, p1=posIndex, p2=placeIndex},callback)
end
--战机过载锁定/解锁  lockFlag 1锁定 0解锁
function socketHelper:planeOLDeviceLock(deviceId,lockFlag,callback)
    self:sendReq("plane.overload.locka",{gid=deviceId, s=lockFlag},callback)
end
--战机过载一键装置配置
function socketHelper:planeOLDevicePosedOneKey(posIndex,callback)
    local params = {}
    if posIndex then
        params.p = posIndex
    end
    self:sendReq("plane.overload.easyseta",params,callback)
end
--战机过载一键卸下配置
function socketHelper:planeOLDeviceTakeOffOneKey(posIndex,callback)
    local params = {}
    if posIndex then
        params.p = posIndex
    end
    self:sendReq("plane.overload.easyunseta",params,callback)
end
--战机过载装置强化
function socketHelper:planeOLDeviceUpRank(deviceId,costTb,lvs,posIndex,placeIndex,callback)
    self:sendReq("plane.overload.upgz",{gid=deviceId,cost=costTb,lvs=lvs,p1=posIndex,p2=placeIndex},callback)
end
--战机过载解锁槽位
function socketHelper:planeOLUnlockPos(posIndex,callback)
    self:sendReq("plane.overload.openpo",{p=posIndex},callback)
end

--获取军演战报（自己或别人的）
function socketHelper:readSharedMilitaryReport(eid,uid,callback)
    self:sendReq("military.reportother",{eid=eid,uid=uid},callback)
end

-- 闪耀钻石
-- active.syzs.refresh 刷新界面
function socketHelper:syzs_refresh(callback)
    self:sendReq("active.syzs.refresh",{},callback)
end
-- active.syzs.lottery 抽奖 //1代币 2钻石
function socketHelper:syzs_lottery(t,callback)
    self:sendReq("active.syzs.lottery",{t=t},callback)
end
-- active.syzs.gems    领取钻石
function socketHelper:syzs_gems(callback)
    self:sendReq("active.syzs.gems",{},callback)
end
-- active.syzs.log 领取日志
function socketHelper:syzs_log(callback)
    self:sendReq("active.syzs.log",{},callback)
end
-- active.syzs.act 激活 1激活 0取消
function socketHelper:syzs_act(act,callback)
    self:sendReq("active.syzs.act",{act=act},callback)
end
-- active.syzs.buy 购买代币
function socketHelper:syzs_buy(num,callback)
    self:sendReq("active.syzs.buy",{num=num},callback)
end
-- active.syzs.task    领取任务
function socketHelper:syzs_task(idx,callback)
    self:sendReq("active.syzs.task",{idx=idx},callback)
end

----------------------------------------------
-- 大洋牛仔 初始化
-- raceId 赛场id 日期+第几场
-- flag 是否需要比赛数据
function socketHelper:boatRaceInit(callback,raceId,flag)
    self:sendReq("boatrace.get",{rid=raceId,flag=flag},callback)
end

-- 大洋牛仔 下注
function socketHelper:boatRaceBet(callback,raceId,boatId,num)
    self:sendReq("boatrace.set.bet",{rid=raceId,boat=boatId,num=num},callback)
end

-- 大洋牛仔 捣蛋
function socketHelper:boatRaceTrick(callback,raceId,boatId)
    self:sendReq("boatrace.set.trick",{rid=raceId,boat=boatId},callback)
end

-- 大洋牛仔 兑换筹码
function socketHelper:boatRaceExchange(callback,raceId,cost,num)
    self:sendReq("boatrace.set.exchange",{rid=raceId,cost=cost,num=num},callback)
end

-- 大洋牛仔 领取任务奖励
function socketHelper:boatRaceTaskReward(callback,raceId,taskId,jetton,isall)
    self:sendReq("boatrace.set.taskReward",{rid=raceId,taskId=taskId,jetton=jetton,isall=isall},callback)
end

-- 大洋牛仔 竞猜奖励
function socketHelper:boatRaceReward(callback,win,rid,boatId)
    self:sendReq("boatrace.set.raceReward",{win=win,rid=rid,boatId=boatId},callback)
end

-- 大洋牛仔 离开比赛
function socketHelper:boatRaceLeave(callback,raceId)
    self:sendReq("boatrace.set.leave",{rid=raceId},callback)
end

-- 大洋牛仔 限购商店初始化
function socketHelper:boatRaceLimitShop(callback)
    self:sendReq("boatrace.get.limitshop",{},callback)
end

-- 大洋牛仔 商店购买
function socketHelper:boatRaceShopBuy(callback,item,shop)
    self:sendReq("boatrace.set.shop",{item=item,shop=shop},callback)
end

-- 大洋牛仔 下注领奖记录
function socketHelper:boatRaceBetRewardLog(callback)
    self:sendReq("boatrace.get.rewardLog",{},callback)
end
----------------------------------------------
-- 战舰涂装 初始化
function socketHelper:boatSkinInit(callback)
    self:sendReq("boatskin.boatskin.init",{},callback)
end

-- 战舰涂装 系统升级
function socketHelper:boatSkinLevelUp(callback,mType)
    self:sendReq("boatskin.boatskin.levelup",{m=mType},callback)
end

-- 战舰涂装 隐藏战舰涂装
function socketHelper:boatSkinHide(callback,fleetKey,hide)
    self:sendReq("boatskin.boatskin.hide",{aid=fleetKey,val=hide},callback)
end

-- 战舰涂装 上阵涂装
function socketHelper:boatSkinEquip(callback,aid,sid)
    self:sendReq("boatskin.boatskin.use",{aid=aid,sid=sid},callback)
end
-- 优惠徽章  
function socketHelper:yhhz_refresh(callback)
    self:sendReq("active.yhhz.refresh",{},callback)
end
-- 购买徽章
function socketHelper:yhhz_buy(idx,t,act,callback)
    self:sendReq("active.yhhz.buy",{idx=idx,t=t,act=act},callback)
end
-- 分解徽章
function socketHelper:yhhz_decompose(ids,callback)
    self:sendReq("active.yhhz.decompose",{ids=ids},callback)
end

-- 环岛龙舟 前进
function socketHelper:hdlz_go(callback)
    self:sendReq("active.hdlz.go",{},callback)
end

-- 环岛龙舟 刷新
function socketHelper:hdlz_refresh(callback)
    self:sendReq("active.hdlz.refresh",{},callback)
end

-- 环岛龙舟 领取任务
function socketHelper:hdlz_task(idx,callback,buyNum)
    if buyNum ~= nil then
        self:sendReq("active.hdlz.task",{idx=idx,num=buyNum},callback)
    else
        self:sendReq("active.hdlz.task",{idx=idx},callback)
    end
end

-- 战机整备
function socketHelper:zjzb_refresh(callback)
    self:sendReq("active.zjzb.refresh",{},callback)
end

-- 战机整备 购买礼包
function socketHelper:zjzb_buy(callback)
    self:sendReq("active.zjzb.buy",{},callback)
end

-- 战机整备     领取奖励
function socketHelper:zjzb_get(idx,t,callback)
    self:sendReq("active.zjzb.get",{idx=idx,t=t},callback)
end

-- 夏日庆典 排行榜
function socketHelper:xrqd_rankingList(callback)
    self:sendReq("active.xrqd.rankingList",{},callback)
end

-- 夏日庆典 阳光普照奖（未上榜积分到达限定值）
function socketHelper:xrqd_comReward(rid,callback)
    self:sendReq("active.xrqd.comReward",{rid=rid},callback)
end

-- 夏日庆典 捐献  "xrqd_a1": 1,//荷花灯  "xrqd_a2": 1//金鱼灯
function socketHelper:xrqd_donate(xrqd_a1,xrqd_a2,rid,callback)
    self:sendReq("active.xrqd.donate",{l={xrqd_a1=xrqd_a1,xrqd_a2=xrqd_a2},rid=rid},callback)
end

-- 夏日庆典 领排行榜奖励 "ranking": 1,//排名 "rid": 1//第几个排行榜
function socketHelper:xrqd_rankingReward(ranking,rid,callback)
    self:sendReq("active.xrqd.rankingReward",{ranking=ranking,rid=rid},callback)
end

-- 夏日庆典 商店兑换
function socketHelper:xrqd_exchange(id,num,callback)
    self:sendReq("active.xrqd.exchange",{id=id,num=num},callback)
end

-- 夏日庆典 商店
function socketHelper:xrqd_shop(callback)
    self:sendReq("active.xrqd.shop",{},callback)
end

-- 夏日庆典 任务
function socketHelper:xrqd_tasks(callback)
    self:sendReq("active.xrqd.tasks",{},callback)
end

-- 夏日庆典 任务列表3中购买礼包或者领取奖励
function socketHelper:xrqd_t3(idx,n,callback)
    self:sendReq("active.xrqd.t3",{idx=idx,n=n},callback)
end

-- 获取ai礼包详细信息
function socketHelper:aiShopGetGiftInfo(callback)
    self:sendReq("aishop.aishop.refresh",{},callback)
end
-- 购买ai礼包  giftIndex  第几个礼包
function socketHelper:aiShopBuyGift(giftIndex,callback)
    self:sendReq("aishop.aishop.buy",{idx=giftIndex},callback)
end

-- 配件组装 刷新
function socketHelper:pjzz_refresh(callback)
    self:sendReq("active.pjzz.refresh",{},callback)
end

-- 配件组装 购买
function socketHelper:pjzz_shop(idx, cost, callback)
    self:sendReq("active.pjzz.shop",{idx=idx, cost=cost},callback)
end

-- 配件组装 重置商店
function socketHelper:pjzz_reset(callback)
    self:sendReq("active.pjzz.reset",{},callback)
end

-- 配件组装 购买记录
function socketHelper:pjzz_getReportLog(callback)
    self:sendReq("active.pjzz.getReportLog",{},callback)
end

-- 徽章活动副本 刷新
function socketHelper:siren_refresh(callback)
    self:sendReq("active.siren.refresh",{},callback)
end

-- 徽章活动副本 购买
function socketHelper:siren_buy(callback)
    self:sendReq("active.siren.buy",{},callback)
end

-- 徽章活动副本 挑战
function socketHelper:siren_battle(t, hero, equip, fleetinfo, plane, at, callback)
    local tb={t=t, hero=hero, equip=equip, fleetinfo=fleetinfo, plane=plane, at=at}
    tb=GF_reqAddTroops(tb,G_FIGHT_TYPE_HZFBAC)
    self:sendReq("active.siren.battle",tb,callback)
end

-- 徽章活动副本 开箱子
function socketHelper:siren_box(id,num,callback)
    self:sendReq("badge.badge.box",{id=id,num=num},callback)
end

-- 徽章活动副本 副本进度箱子领奖
function socketHelper:siren_fubenBox(id,callback)
    self:sendReq("badge.badge.box2",{idx=id},callback)
end

-- 直购礼包
function socketHelper:zglb_refresh(callback)
    self:sendReq("active.zglb.refresh",{},callback)
end

-- 领取礼包
function socketHelper:zglb_get(l,idx,i,callback)
    self:sendReq("active.zglb.get",{l=l,idx=idx,i=i},callback)
end

-- 订阅礼包_刷新
function socketHelper:subscribe_refresh(callback)
    self:sendReq("subscribe.subscribe.refresh",{},callback)
end

-- 订阅礼包__领奖
function socketHelper:subscribe_reward(id,callback)
    self:sendReq("subscribe.subscribe.reward",{id=id},callback)
end

-- 累计签到
function socketHelper:signTotalToSign(callback)
    self:sendReq("user.ljqd.sign",{},callback)
end
-- 累计签到领取大奖
function socketHelper:signTotalGetBigReward(bigIndex,callback)
    self:sendReq("user.ljqd.reward",{idx=bigIndex},callback)
end
-- 累计签到补签
function socketHelper:signTotalSupplement(callback)
    self:sendReq("user.ljqd.recheck",{},callback)
end
-- 累计签到领取合服奖励
function socketHelper:signTotalGetHeFuReward(callback)
    self:sendReq("user.ljqd.mergereward",{},callback)
end

-- 荣耀密令 一键领取
function socketHelper:ryml_get(callback)
    self:sendReq("active.ryml.get",{},callback)
end
-- 荣耀密令 领取荣耀奖励
function socketHelper:ryml_big(i, callback)
    self:sendReq("active.ryml.big",{i=i},callback)
end
-- 未来号_刷新
function socketHelper:wlh_refresh(callback)
    self:sendReq("active.wlh.refresh",{},callback)
end

-- 未来号_购买宝箱
function socketHelper:wlh_buy(idx,num,callback)
    self:sendReq("active.wlh.buy",{idx=idx,num=num},callback)
end

-- 未来号_兑换
function socketHelper:wlh_shop(idx,num,callback)
    self:sendReq("active.wlh.shop",{idx=idx,num=num},callback)
end

--剧情任务数据获取
function socketHelper:getChapterTaskData(callback)
    self:sendReq("chaptertasks.main.init",{},callback)
end
--剧情任务剧情播放完成
function socketHelper:finishChapterTaskSynopsis(chapterIndex,callback)
    self:sendReq("chaptertasks.main.play",{pid=chapterIndex},callback)
end
--剧情任务领奖
function socketHelper:getChapterTaskReward(cmd,taskIndex,callback)
    local params = {}
    if taskIndex then
        params.tid = taskIndex
    end
    self:sendReq(cmd,params,callback)
end

-- 军团累计充值_刷新
function socketHelper:jtczyl_refresh(callback)
    self:sendReq("active.jtczyl.refresh",{},callback)
end
-- 军团累计充值_领个人奖
function socketHelper:jtczyl_person(id,callback)
    self:sendReq("active.jtczyl.person",{id=id},callback)
end
-- 军团累计充值_领军团奖
function socketHelper:jtczyl_alliance(id,num,callback)
    self:sendReq("active.jtczyl.alliance",{id=id,num=num},callback)
end

-- 战略回馈_购买
function socketHelper:zlhk_buy(idx,num,callback)
    self:sendReq("active.zlhk.shop",{id=idx,num=num},callback)
end
-- 战略回馈_领取钻石消费奖励
function socketHelper:zlhk_getCostReward(num,callback)
    self:sendReq("active.zlhk.consume",{num=num},callback)
end
-- 战略回馈_获取排行信息
function socketHelper:zlhk_getRank(cmd,callback)
    self:sendReq(cmd,{},callback)
end
-- 战略回馈_领取排行奖励
function socketHelper:zlhk_getRank(cmd,callback)
    self:sendReq(cmd,{},callback)
end
-- 战略回馈_刷新数据
function socketHelper:zlhk_refresh(callback)
    self:sendReq("active.zlhk.refresh",{},callback)
end

-- 未来招财猫_刷新
function socketHelper:wlzcm_refresh(callback)
    self:sendReq("active.wlzcm.refresh",{},callback)
end

-- 未来招财猫_投入钻石
function socketHelper:wlzcm_doTask(id,gems,callback)
    self:sendReq("active.wlzcm.reward",{id = id, gems = gems},callback)
end

-- 未来招财猫_获得日志
function socketHelper:wlzcm_getLog(callback)
    self:sendReq("active.wlzcm.getReportLog",{},callback)
end

-- 万能芯片_刷新数据
function socketHelper:wnxp_refresh(callback)
    self:sendReq("active.wnxp.refresh",{},callback)
end
-- 万能芯片_领取奖励  (rType领取类型 1任务 2进度 3累充; index1 第几个; index2 第几轮 (只有领取进度奖励时需要),index3 第几个涂装 (只有配置有showBoatskin的时候需要))
function socketHelper:wnxp_getReward(rType,index1,index2,index3,callback)
    self:sendReq("active.wnxp.get",{t=rType,i=index1,r=index2,c=index3},callback)
end

-- VIP特权商店_刷新
function socketHelper:vipShop2_refresh(callback)
    self:sendReq("vipshop.vipshop.refresh",{},callback)
end
-- VIP特权商店_购买
function socketHelper:vipShop2_buy(vip,index,buyNum,callback)
    self:sendReq("vipshop.vipshop.buy",{v=vip,i=index,n=buyNum},callback)
end

-- 尖兵探宝_刷新数据
function socketHelper:jbtb_refresh(callback)
    self:sendReq("active.jbtb.refresh",{},callback)
end
-- 尖兵探宝_刷新奖池
function socketHelper:jbtb_refreshPool(callback)
    self:sendReq("active.jbtb.refpool",{},callback)
end
-- 尖兵探宝_翻牌抽奖(pos 位置)
function socketHelper:jbtb_lottery(pos,callback)
    self:sendReq("active.jbtb.lottery",{index=pos},callback)
end
-- 尖兵探宝_领取充值奖励(num 领奖个数)
function socketHelper:jbtb_getReward(num,callback)
    self:sendReq("active.jbtb.reward",{num=num},callback)
end
-- 尖兵探宝_开始抽奖
function socketHelper:jbtb_goStart(callback)
    self:sendReq("active.jbtb.begin",{},callback)
end
-- 尖兵探宝_获取记录
function socketHelper:jbtb_getLog(callback)
    self:sendReq("active.jbtb.getReportLog",{},callback)
end

-- 海怪来袭-攻打关卡
function socketHelper:hglx_battle(i, hero, equip, fleetinfo, plane, sequipSkill, at, airShipId, callback)
    self:sendReq("active.hglx.battle",{i=i, hero=hero, equip=equip, fleetinfo=fleetinfo, plane=plane, sequipSkill=sequipSkill, at=at, airship=airShipId},callback)
end

-- 海怪来袭
function socketHelper:hglx_refresh(callback)
    self:sendReq("active.hglx.refresh",{},callback)
end

-- 海怪来袭-领取任务奖励
function socketHelper:hglx_task(i,n,callback)
    self:sendReq("active.hglx.task",{i=i,n=n},callback)
end

-- 海怪来袭-小boss参与奖领取
function socketHelper:hglx_bossreward(i,callback)
    self:sendReq("active.hglx.bossreward",{i=i},callback)
end

-- 海怪来袭-排行榜 t排行榜类型 1.军团成员排行榜 2.本服个人积分榜 3.跨服军团积分榜 4.服务器boss积分榜
function socketHelper:hglx_rank(t,callback)
    self:sendReq("active.hglx.rank",{t=t},callback)
end

-- 海怪来袭-排行榜奖励
function socketHelper:hglx_rankreward(t,callback)
    self:sendReq("active.hglx.rankreward",{t=t},callback)
end

-- 神奇海星-刷新
function socketHelper:sqhx_refresh(callback)
    self:sendReq("active.sqhx.refresh",{},callback)
end

-- 神奇海星-get buff
function socketHelper:sqhx_get(t,callback)
    self:sendReq("active.sqhx.get",{t=t},callback)
end

-- 四周年 天天欢庆 初始化
function socketHelper:ac_tthq_refresh(callback)
    self:sendReq("active.tthq.refresh",{},callback)
end

-- 四周年 天天欢庆 领奖
function socketHelper:ac_tthq_get(callback)
    self:sendReq("active.tthq.get",{},callback)
end

-- 表白屋_刷新数据
function socketHelper:bbw_refresh(callback)
    self:sendReq("active.bbw.refresh",{},callback)
end
-- 表白屋_送礼
function socketHelper:bbw_gift(id,callback)
    self:sendReq("active.bbw.reward",{id=id},callback)
end
-- 表白屋_排行
function socketHelper:bbw_getRank(callback)
    self:sendReq("active.bbw.luckyer",{},callback)
end
-- 表白屋_弹幕
function socketHelper:bbw_getDm(callback)
    self:sendReq("active.bbw.barrage",{},callback)
end
function socketHelper:moveResBuild(bid1,bid2,callback)
    self:sendReq("building.change",{bid1=bid1,bid2=bid2},callback)
end

-- 战争指挥部 初始化
function socketHelper:warDirectorInit(callback)
    self:sendReq("wardirector.main.init",{},callback)
end

-- 战争指挥部 建筑解锁
function socketHelper:warDirectorBuildUnlock(callback)
    self:sendReq("wardirector.main.unlock",{},callback)
end

-- 战争指挥部 建筑升级
function socketHelper:warDirectorBuildUnlock(callback)
    self:sendReq("wardirector.upgrade.upgrade",{},callback)
end

-- 战争指挥部 试炼初始化
function socketHelper:warDirectorChanglleInit(callback)
    self:sendReq("wardirector.changlle.init",{},callback)
end

-- 战争指挥部 刷新挑战阵容
function socketHelper:warDirectorChanglleRefresh(callback)
    self:sendReq("wardirector.changlle.refchanglle",{},callback)
end

-- 战争指挥部 战斗
function socketHelper:warDirectorAttack(callback,fleetinfo,hero,equip,plane,sequipSkill,index,at)
    local troopsTb={index=index,fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb, G_warDirector_fleetType)
    self:sendReq("wardirector.changlle.changlle",troopsTb,callback)
end

-- 战争指挥部 挑战次数奖励
function socketHelper:warDirectorChallengeTimesReward(callback,rid)
    self:sendReq("wardirector.changlle.reward",{rid=rid},callback)
end

-- 战争指挥部 军团积分领奖
function socketHelper:warDirectorAPointReward(callback,rid)
    self:sendReq("wardirector.changlle.legionReward",{rid=rid},callback)
end

-- 战争指挥部 军团成员积分排名
function socketHelper:warDirectorMemberPointRank(callback)
    self:sendReq("wardirector.changlle.legionRank",{},callback)
end

-- 战争指挥部 每日任务领奖
function socketHelper:warDirectorTaskReward(callback,cid)
    self:sendReq("wardirector.daliytask.reward",{cid=cid},callback)
end

-- 战争指挥部 技能升级
function socketHelper:warDirectorSkillLevelUp(callback,skillKey)
    self:sendReq("wardirector.skill.upgrade",{jid=skillKey},callback)
end

-- 战争指挥部 技能装配
function socketHelper:warDirectorSkillEquip(callback,skillKey)
    self:sendReq("wardirector.skill.upload",{jid=skillKey},callback)
end

-- 战争指挥部 技能卸下
function socketHelper:warDirectorSkillTakeOff(callback,skillKey,idx)
    self:sendReq("wardirector.skill.unload",{jid=skillKey,lid=idx},callback)
end

-- 战争指挥部 技能修理
-- num：使用维修卡数量   tp：使用钻石补充
function socketHelper:warDirectorSkillRepair(callback,skillKey,dur,num,tp)
    self:sendReq("wardirector.skill.fix",{jid=skillKey,dur=dur,num=num,tp=tp},callback)
end

-- 战争指挥部 技能一键修理
function socketHelper:warDirectorSkillRepairOneKey(callback,num,tp)
    self:sendReq("wardirector.skill.allfix",{num=num,tp=tp},callback)
end

-- 战争指挥部 分解材料
function socketHelper:warDirectorSkillDecompose(callback,did,num)
    self:sendReq("wardirector.reserve.decompose",{num=num,did=did},callback)
end

-- 战争指挥部 购买挑战次数
function socketHelper:warDirectorBuyChallengeTimes(callback,gems)
    self:sendReq("wardirector.changlle.buyTimes",{gems=gems},callback)
end

-- 战争指挥部 每周一星领奖
function socketHelper:warDirectorWeekReward(callback)
    self:sendReq("wardirector.reserve.reward",{},callback)
end

--2019双十一
function socketHelper:double112019PanicBuying( callback,action,shop,sid,shophour,nexthang,buy,item,id)
    local tb={}
    tb["cmd"] ="active.double112019"
    tb["params"] ={action=action,shop=shop,sid =sid,shophour = shophour,nexthang=nexthang, buy=buy,item=item,id=id}
    self:addBaseInfo(tb)
    local  requestStr = G_Json.encode(tb)
    print("2019双十一 抢购",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

--2019双十一 购买特殊礼包
function socketHelper:double112019SpGiftBuy(callback,shop,gems)
    self:sendReq("active.double112019",{action="buyGift",shop=shop,gems=gems},callback)
end

--2019双十一 刷新数据
function socketHelper:double112019Refresh(callback,page,shop)
    local params = {action="getbuyShop",page=page}
    if shop then
        params.shop = shop
    end
    self:sendReq("active.double112019",params,callback)
end

--2019双十一 获取排行数据
function socketHelper:double112019getRankD(callback)
    self:sendReq("active.double112019",{action="ranklist"},callback)
end

--2019双十一 领取排行奖励
function socketHelper:double112019getRankR(callback)
    self:sendReq("active.double112019",{action="rankreward"},callback)
end

--2019双十一 隐藏自己的排行信息 hideFlag 1 隐藏 0 展示
function socketHelper:double112019HideOrShow(hideFlag, callback)
    local params = {action="hide"} 
    if hideFlag == 0 then
        params.action = "cancelhide"
    end
    self:sendReq("active.double112019",params,callback)
end

--2019双十一 抢购分享礼包
function socketHelper:double112019GetShared(callback,id)
    self:sendReq("active.double112019",{action="grabbag",id=id},callback)
end

--2019双十一 领取充值任务奖励
function socketHelper:double112021TaskReward(idx,callback)
    self:sendReq("active.double112019",{action="getchargereward",idx=idx},callback)
end

--2019双十一 选择充值任务奖励
function socketHelper:double112021Selectdg(selectdg,callback)
    self:sendReq("active.double112019",{action="selectdg",selectdg=selectdg},callback)
end

-- 联合军演 房间列表
function socketHelper:unionDrillRoomList(callback)
    self:sendReq("uniondrill.get.roomlist",{},callback)
end

-- 联合军演 创建房间
-- lv:副本难度
function socketHelper:unionDrillCreateRoom(callback,lv)
    self:sendReq("uniondrill.set.create",{lv=lv},callback)
end

-- 联合军演 加入房间
-- rid:房间id
function socketHelper:unionDrillJoinRoom(callback,rid)
    self:sendReq("uniondrill.set.invite",{rid=rid},callback)
end

-- 联合军演 踢出房间
-- rid:房间id
-- tid:踢出玩家id
function socketHelper:unionDrillRemoveUser(callback,rid,tid)
    self:sendReq("uniondrill.set.remove",{rid=rid,tid=tid},callback)
end

-- 联合军演 离开房间
-- rid:房间id
function socketHelper:unionDrillLeaveRoom(callback,rid)
    self:sendReq("uniondrill.set.quit",{rid=rid},callback)
end

-- 联合军演 开启副本
function socketHelper:unionDrillStartBattle(callback,rid)
    self:sendReq("uniondrill.set.open",{rid=rid},callback)
end

-- 联合军演 解散房间
-- rid:房间id
function socketHelper:unionDrillDismissRoom(callback)
    self:sendReq("uniondrill.set.dissolve",{},callback)
end

-- 联合军演 强制退出副本
function socketHelper:unionDrillQuitFuben(callback,rid)
    self:sendReq("uniondrill.set.fquit",{rid=rid},callback)
end

-- 联合军演 维修战损的船
-- costType: 1=稀土 2=钻石
-- costValue: 花费
-- aid:维修那艘船 如果aid为空，则后端会安全部维修处理
-- num:维修单种船的数量
function socketHelper:unionDrillRepairShip(callback,rid,costType,costValue,aid,num)
    local fleetKey = nil
    if aid then
        fleetKey = "a"..aid
    end
    self:sendReq("uniondrill.set.repairtroops",{rid=rid,costtype=costType,cost=costValue,aid=fleetKey,num=num},callback)
end

-- 联合军演 设置防守部队
function socketHelper:unionDrillSaveDefense(callback,rid,fleet,hero,equip,plane,equipSkill,at)
    local tb={rid=rid,fleetinfo=fleet,hero=hero,equip=equip,plane=plane,sequipSkill=equipSkill,at=at}
    tb=GF_reqAddTroops(tb,G_troopType_unionDrill1)
    self:sendReq("uniondrill.set.setdefense",tb,callback)
end

-- 联合军演 商店初始化
function socketHelper:unionDrillShopInit(callback)
    self:sendReq("uniondrill.get.shop",{},callback)
end

-- 联合军演 任务初始化
function socketHelper:unionDrillTaskInit(callback)
    self:sendReq("uniondrill.get.task",{},callback)
end

-- 联合军演 商店购买
function socketHelper:unionDrillShopBuy(callback,id,scores,num,scores1)
    self:sendReq("uniondrill.set.buy",{id=id,scores=scores,num=num,scores1=scores1},callback)
end

-- 联合军演 进攻
function socketHelper:unionDrillAttack(callback,rid,targetid,fleet,hero,equip,plane,equipSkill,heroList,at)
    local troopsTb={rid=rid,targetid=targetid,fleetinfo=fleet,hero=hero,equip=equip,plane=plane,sequipSkill=equipSkill,heroList=heroList,at=at}
    troopsTb=GF_reqAddTroops(troopsTb,G_troopType_unionDrill2)
    self:sendReq("uniondrill.set.attack",troopsTb,callback)
end

-- 联合军演 战报列表
function socketHelper:unionDrillReportList(callback)
    self:sendReq("uniondrill.get.loglist",{mineid=1,maxeid=5},callback)
end

-- 联合军演 战报详情
function socketHelper:unionDrillReportDetail(callback,eid)
    self:sendReq("uniondrill.get.read",{eid=eid},callback)
end

-- 联合军演 部队撤回
function socketHelper:unionDrillTroopReturn(callback,rid,cid,cost)
    self:sendReq("uniondrill.set.withdraw",{rid=rid,cid=cid,cost=cost},callback)
end

-- 联合军演 部队加速
function socketHelper:unionDrillTroopSpeedUp(callback,rid,cid,cost)
    self:sendReq("uniondrill.set.speedup",{rid=rid,cid=cid,cost=cost},callback)
end

-- 联合军演 部队详情
function socketHelper:unionDrillTroopDetail(callback,rid,cid)
    self:sendReq("uniondrill.get.getc",{rid=rid,cid=cid},callback)
end

-- 联合军演 驻防部队返回
function socketHelper:unionDrillTroopHelpBack(callback,rid,cid)
    self:sendReq("uniondrill.set.back",{rid=rid,cid=cid},callback)
end

-- 联合军演 海岛灭火
function socketHelper:unionDrillTroopOutFire(callback,rid,cost)
    self:sendReq("uniondrill.set.outfire",{rid=rid,cost=cost},callback)
end

-- 联合军演 获取结算数据
function socketHelper:unionDrillTroopGetResult(callback,rid)
    self:sendReq("uniondrill.get.getresult",{rid=rid},callback)
end

-- 联合军演 复活队友
function socketHelper:unionDrillRevive(callback,rid,targetid,use)
    self:sendReq("uniondrill.set.resurgen",{rid=rid,targetid=targetid,use=use},callback)
end

-- 联合军演 侦查敌方
function socketHelper:unionDrillScout(callback,rid,targetid)
    self:sendReq("uniondrill.set.scout",{rid=rid,targetid=targetid},callback)
end

-- 联合军演 快速加入
function socketHelper:unionDrillFastJoin(callback)
    self:sendReq("uniondrill.set.fastjoin",{},callback)
end

-- 联合军演 刷新我方出征队列数据(优化卡顿添加的接口)
function socketHelper:unionDrillTroopQueueRefresh(callback)
    self:sendReq("uniondrill.get.updata",{},callback)
end

-- 联合军演 刷新战场数据
function socketHelper:unionDrillBattleDataRefresh(callback, rid)
    self:sendReq("uniondrill.get.btdata",{rid=rid},callback)
end

-- 联合军演 扫荡
function socketHelper:unionDrillRaid(callback)
    self:sendReq("uniondrill.get.raid",{},callback)
end

-- 永攀高峰_刷新数据
function socketHelper:ypgf_refresh(callback)
    self:sendReq("active.ypgf.refresh",{},callback)
end

-- 永攀高峰_抽奖
function socketHelper:ypgf_lottery(num,callback)
    self:sendReq("active.ypgf.lottery",{num=num},callback)
end

-- 永攀高峰_领取保底奖励
function socketHelper:ypgf_getReward(callback)
    self:sendReq("active.ypgf.get",{},callback)
end

-- 永攀高峰_获取日志
function socketHelper:ypgf_getLog(callback)
    self:sendReq("active.ypgf.log",{},callback)
end

-- 新兵招募初始化
function socketHelper:recruit_init(callback)
    self:sendReq("recruit.main.init",{},callback)
end

-- 老兵招募福利
function socketHelper:recruit_oldreward(tp,rid,callback)
    self:sendReq("recruit.main.oldreward",{tp=tp, rid=rid},callback)
end

-- 新兵任务奖励
function socketHelper:recruit_newreward(tp,rid,callback)
    self:sendReq("recruit.main.newreward",{tp=tp, rid=rid},callback)
end

-- 积分商店
function socketHelper:recruit_shop(rid,num,callback)
    self:sendReq("recruit.main.shop",{rid=rid,num=num},callback)
end

-- 查询已经招募玩家
function socketHelper:recruit_find(callback)
    self:sendReq("recruit.main.find",{},callback)
end

-- 查询返利
function socketHelper:recruit_rebate(callback)
    self:sendReq("recruit.main.rebate",{},callback)
end

-- 查询返利领奖
function socketHelper:recruit_reward(id,buid,num,callback)
    self:sendReq("recruit.main.reward",{id=id,buid=buid,num=num},callback)
end

-- 新兵招募检测是否同意
function socketHelper:recruit_agree(aid,callback)
    self:sendReq("recruit.main.agree",{aid=aid},callback)
end
-- 添砖加瓦  刷新数据
function socketHelper:tzjw_refresh(callback)
    self:sendReq("active.tzjw.refresh",{},callback)
end

-- 添砖加瓦 主动维修(支持多选数量)
function socketHelper:tzjw_repair(num,callback)
    self:sendReq("active.tzjw.donate",{t=1,n=num},callback)
end

-- 添砖加瓦 捐献（1次性全部进行捐献）
function socketHelper:tzjw_donate(callback)
    self:sendReq("active.tzjw.donate",{t=2},callback)
end

-- 添砖加瓦  一键领取维修阶段奖励
function socketHelper:tzjw_getAllLvReward(callback)
    self:sendReq("active.tzjw.lvreward",{},callback)
end

--[[ 添砖加瓦  领取某阶段的维修奖励
function socketHelper:tzjw_getLvReward(lvIndex,callback)
    self:sendReq("tzjw.refresh",{},callback)
end]]--功能取消

-- 添砖加瓦  获取维修贡献榜
function socketHelper:tzjw_getRank(callback)
    self:sendReq("active.tzjw.rank",{},callback)
end

-- 添砖加瓦  领取维修任务奖励
function socketHelper:tzjw_getTaskReward(taskIndex,callback)
    self:sendReq("active.tzjw.task",{i=taskIndex},callback)
end

-- 添砖加瓦 商店兑换(支持多选兑换数量)
function socketHelper:tzjw_exchange(exchangeIndex,exchangeNum,callback)
    self:sendReq("active.tzjw.shop",{i=exchangeIndex,n=exchangeNum},callback)
end


-- 贸易护航删除掠夺战报 logtype  -- 1 抢夺日志 2 护航日志
function socketHelper:alienweapon_dellog(eid,callback,logtype)
    local params = {logtype=logtype}
    if eid then
        params.id = eid
    else
        params.del = 1
    end
    self:sendReq("alienweapon.dellog",params,callback)
end

--获取大战公告信息 tType 大战类型(1军团 2区域战 3军团跨服战 4怒海争锋)
function socketHelper:warTactics_get(tType,callback)
    self:sendReq("user.notice.get",{t=tType},callback)
end
--更改大战公告信息  msg 内容  tType 大战类型(1军团 2区域战 3军团跨服战 4怒海争锋)
function socketHelper:warTactics_set(msg,tType,callback)
    self:sendReq("user.notice.set",{text=msg,t=tType},callback)
end
--点赞大战公告信息 tType 大战类型(1军团 2区域战 3军团跨服战 4怒海争锋)
function socketHelper:warTactics_like(tType,callback)
    self:sendReq("user.notice.like",{t=tType},callback)
end

--收集海星 刷新数据
function socketHelper:sjhx_refresh(callback)
    self:sendReq("active.sjhx.refresh",{},callback)
end

--收集海星 刷新buff
function socketHelper:sjhx_refreshBuff(gemCost,callback)
    self:sendReq("active.sjhx.lottery",{g=gemCost},callback)
end

--收集海星 激活buff
function socketHelper:sjhx_activitionBuff(callback)
    self:sendReq("active.sjhx.active",{},callback)
end

--可选登录领奖 刷新数据
function socketHelper:kxdllj_refresh(callback)
    self:sendReq("active.kxdllj.refresh",{},callback)
end

--可选登录领奖 领取每日奖励
function socketHelper:kxdllj_getDailyReward(callback)
    self:sendReq("active.kxdllj.get",{},callback)
end

--可选登录领奖 领取可选奖励
function socketHelper:kxdllj_getSelectReward(callback, i)
    self:sendReq("active.kxdllj.select",{i=i},callback)
end

-- 巅峰竞技场 初始化
-- t:1=挑战列表 or 2=晋级列表
-- c:为2 则进行换一批操作
function socketHelper:peakArenaInit(callback,t,c)
    self:sendReq("peakarena.peakarena.opponent",{t=t,c=c},callback)
end

-- 巅峰竞技场 参战服务器列表
function socketHelper:peakArenaServerList(callback)
    self:sendReq("peakarena.peakarena.serverlist",{},callback)
end

-- 巅峰竞技场 对手详情
-- i：序号
-- t：1=挑战 2=晋级
function socketHelper:peakArenaOpponentInfo(callback,i,t)
    self:sendReq("peakarena.peakarena.opponentinfo",{i=i,t=t},callback)
end

-- 巅峰竞技场 设置防守部队
function socketHelper:peakArenaOpponentSetTroops(callback,fleetinfo,hero,equip,plane,heroList,sequipSkill,at)
    local troopsTb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,heroList=heroList,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb,G_troopType_peakArena1)
    self:sendReq("peakarena.peakarena.troops",troopsTb,callback)
end

-- 巅峰竞技场 挑战对手
-- i：序号
-- t：1=挑战 2=晋级 3=挑战自己
function socketHelper:peakArenaOpponentChallenge(callback,fleetinfo,hero,equip,plane,sequipSkill,i,t, at)
    local troopsTb={i=i,t=t,fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    troopsTb=GF_reqAddTroops(troopsTb,G_troopType_peakArena2)
    self:sendReq("peakarena.peakarena.battle",troopsTb,callback)
end

-- 巅峰竞技场 扫荡
function socketHelper:peakArenaRaid(callback,i,n)
    self:sendReq("peakarena.peakarena.raid",{i=i,n=n},callback)
end

-- 巅峰竞技场 购买挑战次数
-- use：花费钻石
function socketHelper:peakArenaBuyChallengeTimes(callback,use)
    self:sendReq("peakarena.peakarena.buytimes",{use=use},callback)
end

-- 巅峰竞技场 商店初始化
function socketHelper:peakArenaShopGet(callback)
    self:sendReq("peakarena.peakarena.shopinfo",{},callback)
end

-- 巅峰竞技场 商店购买
-- i:商品id
-- n:数量
-- t:1积分商店 2结算商店
-- sc:积分消耗
-- gc:钻石小号
function socketHelper:peakArenaShopBuy(callback,i,n,t,sc,gc)
    self:sendReq("peakarena.peakarena.shop",{i=i,n=n,t=t,sc=sc,gc=gc},callback)
end

-- 巅峰竞技场 任务奖励一键领取
function socketHelper:peakArenaTaskOneKeyReward(callback)
    self:sendReq("peakarena.peakarena.task",{},callback)
end

-- 巅峰竞技场 购买属性
function socketHelper:peakArenaBuyBuff(callback,i,tid)
    self:sendReq("peakarena.peakarena.attribute",{i=i,tid=tid},callback)
end

-- 巅峰竞技场 钻石鼓舞
-- t:鼓舞次数
-- n:鼓舞人气数
-- g:消耗钻石数
function socketHelper:peakArenaAddPopulary(callback,t,n,g)
    self:sendReq("peakarena.peakarena.contribution",{t=t,n=n,g=g},callback)
end

-- 巅峰竞技场 3种排行榜
-- rType: 1=贡献名单 2=人气登顶 3=个人段位排行
function socketHelper:peakArenaRankList(callback,t)
    self:sendReq("peakarena.peakarena.rank",{t=t},callback)
end

-- 巅峰竞技场 获取跨服ip地址
function socketHelper:peakArenaCrossInfo(callback)
    self:sendReq("peakarena.peakarena.crossinfo",{},callback)
end


--抢购活动 刷新
function socketHelper:qghd_refresh(callback)
    self:sendReq("active.qghd.refresh",{},callback)
end

--抢购活动 领取奖励
function socketHelper:qghd_getReward(dayIndex,callback)
    self:sendReq("active.qghd.get",{i=dayIndex},callback)
end


--红包雨 刷新
function socketHelper:hby_refresh(callback)
    self:sendReq("active.hby.refresh",{},callback)
end

--红包雨 抢购红包
function socketHelper:hby_getReward(callback)
    self:sendReq("active.hby.get",{},callback)
end

--红包雨 获取抢购记录
function socketHelper:hby_getLog(callback)
    self:sendReq("active.hby.getReportLog",{},callback)
end

--将领副官：激活副官
--@ hid:将领id， adjPoint:要激活的副官槽位索引， costProps:激活所消耗的道具[道具id=数量,...]
function socketHelper:adjActivate(callback, hid, adjPoint, costProps)
    print("激活副官")
    self:sendReq("hero.activated",{hid = hid, lid = adjPoint, props = costProps},callback)
end

--将领副官：装配或替换副官
--@ hid:将领id， adjPoint:要装备或替换的副官槽位索引， adjId:要装配或替换的副官id
function socketHelper:adjEquip(callback, hid, adjPoint, adjId)
    print("装配或替换副官")
    self:sendReq("hero.opeadjutant",{hid = hid, lid = adjPoint, adjid = adjId},callback)
end

--将领副官：升级副官
--@ hid:将领id， adjPoint:要升级的副官槽位索引
function socketHelper:adjUpgrade(callback, hid, adjPoint)
    print("升级副官")
    self:sendReq("hero.upgradeadjutant",{hid = hid, lid = adjPoint},callback)
end

--将领副官：招募副官
function socketHelper:adjLottery(callback, free, num, cost, prop, zh)
    print("招募副官")
    local paramTb = {free = free, num = num, cost=cost, prop=prop}
    if zh == true then
        paramTb.zh = 1
    end
    self:sendReq("hero.adjlottery.lottery",paramTb,callback)
end

--将领副官：招募招募副官宝箱开奖
function socketHelper:adjLotteryOpenBox(callback, num)
    print("招募副官宝箱开奖")
    self:sendReq("hero.adjlottery.openbox",{num = num},callback)
end

--将领副官：招募记录
function socketHelper:adjLotteryLog(callback, num)
    print("招募副官记录")
    self:sendReq("lotterylog.log.get",{num = num},callback)
end

-- 消消乐 详情
function socketHelper:sxrpg_init(callback)
    self:sendReq("minigame.sxrpg.init",{},callback)
end

-- 消消乐 解锁战舰
function socketHelper:sxrpg_unlockship(aid, callback)
    self:sendReq("minigame.sxrpg.unlockship",{aid=aid},callback)
end

-- 消消乐 购买道具
-- "pid": 1,//道具在配置中的下标
-- "costGems": 40,//消耗的钻石 校验用
-- "num": 2//购买的数量
function socketHelper:sxrpg_buyprops(pid, costGems, num, callback)
    self:sendReq("minigame.sxrpg.buyprops",{pid=pid, costGems=costGems, num=num},callback)
end

-- 消消乐 使用道具
function socketHelper:sxrpg_useprops(pid, num, callback)
    self:sendReq("minigame.sxrpg.useprops",{pid=pid, num=num},callback)
end

-- 消消乐 购买挑战次数(前端直接进挑战)
function socketHelper:sxrpg_buytimes(costGems, bt, callback)
    self:sendReq("minigame.sxrpg.buytimes",{costGems=costGems, bt=bt},callback)
end

-- 消消乐 挑战结算
function socketHelper:sxrpg_endgame(ly, win, key, bt, callback)
    self:sendReq("minigame.sxrpg.endgame",{ly=ly, win=win, key=key, bt=bt},callback)
end

-- 消消乐 复活
function socketHelper:sxrpg_revive(t,cost,callback)
    self:sendReq("minigame.sxrpg.revive",{t=t,cost=cost},callback)
end

-- 消消乐 排行榜
function socketHelper:sxrpg_getRanking(callback)
    self:sendReq("minigame.sxrpg.getRanking",{},callback)
end

-- 消消乐 成就领取
function socketHelper:sxrpg_getCJDraw(i1, i2, callback)
    self:sendReq("minigame.sxrpg.getachrwd",{i1=i1, i2=i2},callback)
end
--金币礼包购买
function socketHelper:jblb_getGift(acId,itemIndex,itemNum,callback)
    local params = {id=acId,idx=itemIndex,num=itemNum}
    if itemNum then
        params["num"] = itemNum
    end
    self:sendReq("jblb.jblb.get",params,callback)
end
--金币礼包刷新活动数据
function socketHelper:jblb_refreshData(acId,callback)
    self:sendReq("jblb.jblb.refresh",{id=acId},callback)
end

--将领授勋优化 all=0完成某个将领授勋任务/all=1完成所有剩余的将领授勋任务
function socketHelper:heroHonorFinish(hid,cost,all,callback)
    self:sendReq("hero.buyfeat",{hid=hid,cost=cost,all=all},callback)
end

--装备科技一键升级
function socketHelper:redEquipTechUpgradeOneKey(techClass,callback)
    self:sendReq("sequip.redequip.easyup",{m=techClass},callback)
end

--装备科技一键重置
function socketHelper:redEquipTechReset(techClass,cost,callback)
    self:sendReq("sequip.redequip.resettree",{m=techClass,usegem=cost},callback)
end


--闹元宵刷新活动数据
function socketHelper:nyx_refresh(callback)
    self:sendReq("active.nyx.refresh",{},callback)
end

--闹元宵领取累计充值奖励
function socketHelper:nyx_getReward(index,callback)
    self:sendReq("active.nyx.total",{i=index},callback)
end

--闹元宵领取每日充值奖励
function socketHelper:nyx_getDailyReward(callback)
    self:sendReq("active.nyx.get",{},callback)
end

--闹元宵补签
function socketHelper:nyx_sign(callback)
    self:sendReq("active.nyx.sign",{},callback)
end

-- 补给舰 时空合成器 生产
function socketHelper:tenderExtProduce(callback,quality)
    self:sendReq("tender.ext.produce",{quality=quality},callback)
end

-- 补给舰 时空合成器 收取
function socketHelper:tenderExtCollect(callback,idx)
    self:sendReq("tender.ext.collect",{idx=idx},callback)
end

-- 补给舰 时空合成器 取消生产
function socketHelper:tenderExtCancel(callback,idx)
    self:sendReq("tender.ext.cancel",{idx=idx},callback)
end

-- 补给舰 时空合成器 加速生产
function socketHelper:tenderExtSpeedUp(callback,idx,cost)
    self:sendReq("tender.ext.speedUp",{idx=idx,cost=cost},callback)
end

-- 补给舰 时空合成器 加速生产(道具)
function socketHelper:tenderExtSpeedUpByItem(callback,idx,item)
    self:sendReq("tender.ext.speedUpByItem",{idx=idx,item=item},callback)
end

-- 补给舰 时空合成器 解锁
function socketHelper:tenderExtUnlock(callback,quality)
    self:sendReq("tender.ext.unlock",{quality=quality},callback)
end

--女神装备刷新活动数据
function socketHelper:nszb_refresh(callback)
    self:sendReq("active.nszb.refresh",{},callback)
end

--女神装备领取积分奖励
function socketHelper:nszb_getReward(rIndex,callback)
    self:sendReq("active.nszb.get",{i=rIndex},callback)
end

--女神装备购买商店物品
function socketHelper:nszb_buy(sIndex,num,callback)
    self:sendReq("active.nszb.shop",{i=sIndex,n=num},callback)
end

--涂装兑换刷新活动数据
function socketHelper:tzdh_refresh(callback)
    self:sendReq("active.tzdh.refresh",{},callback)
end

--涂装兑换领取累计充值奖励
function socketHelper:tzdh_getReward(callback)
    self:sendReq("active.tzdh.get",{},callback)
end

--涂装兑换抽奖
-- "n": 1,     // 抽奖数量
-- "t": 0,     // 抽奖类型 0免费 1代币 2钻石
-- "u": 0,     // 消耗数量
function socketHelper:tzdh_lottery(lotteryNum,costType,costNum,callback)
    self:sendReq("active.tzdh.lottery",{n=lotteryNum,t=costType,u=costNum},callback)
end

--涂装兑换 兑换涂装
function socketHelper:tzdh_exchange(eIndex,callback)
    self:sendReq("active.tzdh.shop",{i=eIndex},callback)
end

--涂装兑换 抽奖记录
function socketHelper:tzdh_getLog(callback)
    self:sendReq("active.tzdh.log",{},callback)
end

-- 日常任务第三版 刷新
function socketHelper:dailyTask3_refresh(callback)
    self:sendReq("dailytask.reward.refresh3",{},callback)
end

-- 日常任务第三版 领奖
function socketHelper:dailyTask3_pointReward(callback,tid)
    self:sendReq("dailytask.reward.point3",{tid=tid},callback)
end

-- 副官特训 刷新
function socketHelper:fgtx_refresh(callback)
    self:sendReq("active.fgtx.refresh",{},callback)
end

-- 副官特训 进度奖
function socketHelper:fgtx_reward(callback)
    self:sendReq("active.fgtx.reward",{},callback)
end

-- 副官特训 任务奖
function socketHelper:fgtx_task(i, callback)
    self:sendReq("active.fgtx.task",{i=i},callback)
end

-- 枪火炮弹 刷新
function socketHelper:qhpd_refresh(callback)
    self:sendReq("active.qhpd.refresh",{},callback)
end

-- 枪火炮弹 奖励 "d": 1, 第几天 "i": 1, 第几项 "c": 1, 选择奖励
function socketHelper:qhpd_get(d, i, c, callback)
    self:sendReq("active.qhpd.get",{d=d, i=i, c=c},callback)
end

-- 枪火炮弹 累计充值天数奖励
function socketHelper:qhpd_total(i, callback)
    self:sendReq("active.qhpd.total",{i=i},callback)
end

-- 云春游 刷新数据
function socketHelper:ycy_refresh(callback)
    self:sendReq("active.ycy.refresh",{},callback)
end

-- 云春游 礼包购买
-- i索引 n数量
function socketHelper:ycy_buyGift(callback,i,n)
    self:sendReq("active.ycy.shop",{i=i,n=n},callback)
end

-- 云春游 上色
-- i索引 t每种颜色上色数量
function socketHelper:ycy_addColor(callback,i,t)
    self:sendReq("active.ycy.color",{i=i,t=t},callback)
end

-- 云春游 任务领奖
function socketHelper:ycy_task(callback,i)
    self:sendReq("active.ycy.task",{i=i},callback)
end

-- 云春游 奖励领取
-- t 1个人 2军团 
function socketHelper:ycy_reward(callback,t,i)
    self:sendReq("active.ycy.reward",{t=t,i=i},callback)
end

-- 云春游 排行榜
function socketHelper:ycy_rank(callback)
    self:sendReq("active.ycy.rank",{},callback)
end

-- i  useirnfo中flags.dvip.v中的下标
function socketHelper:vipDailyReward(callback,i)
    self:sendReq("user.dailyvip.getrwd",{i=i},callback)
end

--副官青睐 刷新
function socketHelper:fgql_refresh(callback)
    self:sendReq("active.fgql.refresh",{},callback)
end

--副官青睐 领取任务奖励
function socketHelper:fgql_task(i,callback)
    self:sendReq("active.fgql.task",{i=i},callback)
end

--副官青睐 选择副官
--i:主页索引  c:可选副官索引
function socketHelper:fgql_choose(i,c,callback)
    self:sendReq("active.fgql.choose",{i = i,c = c},callback)
end

--副官青睐 捐献
--i:索引  c:数量(已捐献+n不能超过当前捐献上限)
function socketHelper:fgql_give(i,n,callback)
    self:sendReq("active.fgql.give",{i = i,n = n},callback)
end

--副官青睐 购买礼包/商店购买
--t:类型 1礼包 2商店  i:索引  c:数量
function socketHelper:fgql_buy(t,i,n,callback)
    self:sendReq("active.fgql.buy",{t = t,i = i,n = n},callback)
end

--穿云破雾 刷新
function socketHelper:cypw_refresh(callback)
    self:sendReq("active.cypw.refresh",{},callback)
end

--穿云破雾 任务
function socketHelper:cypw_task(i,callback)
    self:sendReq("active.cypw.task",{i=i},callback)
end

--穿云破雾 商店购买
--i:索引  u:代币使用数量,不使用传0
function socketHelper:cypw_shop(i,u,callback)
    self:sendReq("active.cypw.shop",{i=i,u=u},callback)
end

--AI研发 刷新
function socketHelper:aiyf_refresh(callback)
    self:sendReq("active.aiyf.refresh",{},callback)
end

--AI研发 任务
function socketHelper:aiyf_task(i,callback)
    self:sendReq("active.aiyf.task",{i=i},callback)
end

--航海基金
function socketHelper:hhjj_refresh(callback)
    self:sendReq("active.hhjj.refresh",{},callback)
end

--领取奖励
function socketHelper:get(i,callback)
    self:sendReq("active.hhjj.get",{i=i},callback)
end

--选择奖励
-- "i 基金索引 l [1,1,1,1,1] 奖励索引
function socketHelper:hhjj_select(i, l, callback)
    self:sendReq("active.hhjj.select",{i=i, l=l},callback)
end

--解锁基金
function socketHelper:hhjj_unlock(i,callback)
    self:sendReq("active.hhjj.unlock",{i=i},callback)
end

-- 内政官 刷新
function socketHelper:minister_refresh(callback)
    self:sendReq("minister.minister.refresh",{},callback)
end

-- 内政官 内政官安装技能/建筑委派内政官
-- "id": "g1",     // 内政官id/建筑id
-- "set": "m1",    // 需要安装的技能id/内政官id
-- "idx": 2,       // 位置(只有建筑id需要传)
function socketHelper:minister_set(id, set, idx, callback)
    self:sendReq("minister.minister.set",{id=id, set=set, idx=idx},callback)
end

-- 内政官 技能 合成/升级
 -- "sid": "e301",            // 技能id
function socketHelper:minister_skill(sid, callback)
    self:sendReq("minister.minister.skill",{sid=sid},callback)
end

-- 内政官 碎片分解经验/卸载技能
-- "id": "m1",                 // 内政官id/碎片id
-- "n": 5,                     // 碎片数量(只有分解碎片需要)
function socketHelper:minister_unset(id, n, callback)
    self:sendReq("minister.minister.unset",{id=id, n=n},callback)
end

-- 内政官 合成/升级/升星/兑换升星
-- "id": "m1",              // 内政官id
function socketHelper:minister_upgrade(id, callback)
    self:sendReq("minister.minister.upgrade",{id=id},callback)
end

-- 万能碎片兑换普通碎片
function socketHelper:minister_exchange(id, n, callback)
    self:sendReq("minister.minister.exchange",{id=id, n=n},callback)
end

-- 内政官 一键委任
function socketHelper:minister_auto(callback)
    self:sendReq("minister.minister.recommend",{},callback)
end

-- 内政官 抽奖
function socketHelper:minister_lottery(n, callback)
    self:sendReq("minister.minister.lottery",{n=n},callback)
end

-- 内政官 领取
function socketHelper:minister_exreward(callback)
    self:sendReq("minister.minister.exreward",{},callback)
end

-- 内政官 抽奖记录
function socketHelper:minister_log(callback)
    self:sendReq("minister.minister.log",{},callback)
end

-- AI能量图 刷新
function socketHelper:ainlt_refresh(callback)
    self:sendReq("active.ainlt.refresh",{},callback)
end

-- AI能量图 抽奖
function socketHelper:ainlt_lottery(n, callback)
    self:sendReq("active.ainlt.lottery",{n=n},callback)
end

-- AI能量图 抽奖记录
function socketHelper:ainlt_log(callback)
    self:sendReq("active.ainlt.log",{},callback)
end

-- AI能量图 兑换
function socketHelper:ainlt_shop(i, n, callback)
    self:sendReq("active.ainlt.shop",{i=i, n=n},callback)
end

-- 军章制作 刷新
function socketHelper:jzzz_refresh(callback)
    self:sendReq("active.jzzz.refresh",{},callback)
end

-- 军章制作 抽奖 t  抽奖类型 1-3  n  抽奖数量
function socketHelper:jzzz_lottery(t, n, callback)
    self:sendReq("active.jzzz.lottery",{t=t, n=n},callback)
end

-- 军章制作 抽奖日志
function socketHelper:jzzz_log(callback)
    self:sendReq("active.jzzz.log",{},callback)
end

-- 军章制作 完成任务并领奖
function socketHelper:jzzz_finish(callback)
    self:sendReq("active.jzzz.finish",{},callback)
end

-- 军章制作 刷新任务
function socketHelper:jzzz_newtask(callback)
    self:sendReq("active.jzzz.newtask",{},callback)
end

-- 军章制作 商店兑换 g组 i索引 n数量
function socketHelper:jzzz_shop(g,i,n,callback)
    self:sendReq("active.jzzz.shop",{g=g,i=i,n=n},callback)
end

-- 军章制作 直购测试接口
function socketHelper:jzzz_zgTest(callback)
    self:sendReq("active.jzzz.zgtest",{},callback)
end

-- 数据刷新
function socketHelper:wnmh_refresh(callback)
    self:sendReq("active.wnmh.refresh",{},callback)
end

-- 兑换
function socketHelper:wnmh_exchange(g, i, callback)
    self:sendReq("active.wnmh.exchange",{g=g, i=i},callback)
end

-- 数据刷新
function socketHelper:hgwj_refresh(callback)
    self:sendReq("active.hgwj.refresh",{},callback)
end

-- 开箱子
function socketHelper:hgwj_getBoxReward(i, callback)
    self:sendReq("active.hgwj.box",{i=i},callback)
end

-- 排行榜数据获取: 1个人 2军团
function socketHelper:hgwj_getRankData(type, callback)
    self:sendReq("active.hgwj.rank",{t=type},callback)
end

-- 排行奖励领取: 1个人 2军团
function socketHelper:hgwj_getRankReward(type, callback)
    self:sendReq("active.hgwj.reward",{t=type},callback)
end

-- 数据刷新
function socketHelper:zcrw_refresh(callback)
    self:sendReq("active.zcrw.refresh",{},callback)
end

-- 领箱子
function socketHelper:zcrw_getBoxReward(i, callback)
    self:sendReq("active.zcrw.box",{i=i},callback)
end

-- 领任务奖励
function socketHelper:zcrw_getTaskReward(g, i, callback)
    self:sendReq("active.zcrw.task",{g=g, i=i},callback)
end

--聊天大喇叭
function socketHelper:chat_public_msg(parmTb, callback)
    self:sendReq("chat.chat.speaker",parmTb,callback)
end

-- 探宝大作战活动数据刷新
function socketHelper:tbdzz_refresh(callback)
    self:sendReq("active.tbdzz.refresh",{}, callback)
end

-- 探宝大作战领取任务奖励 i（任务索引）
function socketHelper:tbdzz_task(i, callback)
    self:sendReq("active.tbdzz.task",{i=i}, callback)
end

-- 探宝大作战抽奖 n 连续抽几次（1或者10）
function socketHelper:tbdzz_lottery(n, callback)
    self:sendReq("active.tbdzz.lottery",{n=n}, callback)
end

-- 探宝大作战领取累计抽奖次数奖励 i（箱子索引）
function socketHelper:tbdzz_box(i, callback)
    self:sendReq("active.tbdzz.box",{i=i}, callback)
end

-- 探宝大作战抽奖日志
function socketHelper:tbdzz_log(callback)
    self:sendReq("active.tbdzz.log",{}, callback)
end

-- 军团开采队 数据刷新
function socketHelper:jtkcd_refresh(callback)
    self:sendReq("active.jtkcd.refresh",{},callback)
end

-- 军团开采队 领取积分奖励
function socketHelper:jtkcd_getReward(awardType, callback)
    self:sendReq("active.jtkcd.get",{t=awardType},callback)
end

-- 军团开采队 军团成员排行数据获取
function socketHelper:jtkcd_getRankData(callback)
    self:sendReq("active.jtkcd.rank",{},callback)
end

-- 军团开采队 本地服模拟直购
function socketHelper:jtkcd_zgTest(product_name, callback)
    self:sendReq("active.jtkcd.zgtest",{product_name=product_name},callback)
end

--五周年_facebook链接 todo
-- function socketHelper:anniversary5_fbURL(callback)
--     self:sendReq("active.anniversary5.fbURL",{},callback)
-- end

-- 五星同 盟刷新
function socketHelper:wxtm_refresh(callback)
    self:sendReq("active.wxtm.refresh",{},callback)
end

-- 五星同盟 排行榜
function socketHelper:wxtm_rank(i,callback)
    self:sendReq("active.wxtm.rank",{i=i},callback)
end

-- 五星同盟 领排行奖励
function socketHelper:wxtm_getRankReward(d, t, callback)
    self:sendReq("active.wxtm.reward",{d=d, t=t},callback)
end

-- 五星同盟 打怪兽
function socketHelper:wxtm_battle(n, hero, equip, fleetinfo, plane, sequipSkill, at, airShipId, callback)
    local tb={n=n, hero=hero, equip=equip, fleetinfo=fleetinfo, plane=plane, sequipSkill=sequipSkill, at=at, airship=airShipId}
    -- tb=GF_reqAddTroops(tb)
    self:sendReq("active.wxtm.battle",tb,callback)
end

-- 五星同盟 修基地
function socketHelper:wxtm_repairBase(n, d, callback)
    self:sendReq("active.wxtm.recover",{n=n, d=d},callback)
end

-- 五星同盟 领任务奖励
function socketHelper:wxtm_getTaskReward(i, callback, n)
    if n ~= nil then
        self:sendReq("active.wxtm.task",{i=i, n=n},callback)
    else
        self:sendReq("active.wxtm.task",{i=i},callback)
    end

end

-- 五星同盟 守卫商店兑换 第几天 第几个 多少个
function socketHelper:wxtm_shop(d, i, n, callback)
    self:sendReq("active.wxtm.shop",{d=d, i=i, n=n},callback)
end

-- 刷新
function socketHelper:flzb_refresh(callback)
    self:sendReq("active.flzb.refresh",{},callback)
end

-- 折扣商店
function socketHelper:flzb_dshop(i,n,callback)
    self:sendReq("active.flzb.dshop",{i=i, n=n},callback)
end

-- 积分奖励领取
function socketHelper:flzb_reward(type, i, callback)
    self:sendReq("active.flzb.reward",{type=type,i=i},callback)
end

-- 兑换商店
function socketHelper:flzb_rshop(i,n,callback)
    self:sendReq("active.flzb.rshop",{i=i, n=n},callback)
end

-- 旋涡探宝 数据刷新
function socketHelper:xwtb_refresh(callback)
    self:sendReq("active.xwtb.refresh",{},callback)
end

-- 旋涡探宝 抽奖 i 单抽选择的目标 a 是否为多抽
function socketHelper:xwtb_lottery(i, a, callback)
    self:sendReq("active.xwtb.lottery",{i=i, a=a},callback)
end

-- 旋涡探宝 选择奖励/前往下层  t（1选择奖励 2下层） i （大奖索引）
function socketHelper:xwtb_action(t, i, callback)
    self:sendReq("active.xwtb.action",{i=i, t=t},callback)
end

-- 旋涡探宝 领任务奖励
function socketHelper:xwtb_task(i, n, gms,callback)
    self:sendReq("active.xwtb.task",{i=i,n=n,gms=gms},callback)
end

-- 至臻精选 刷新
function socketHelper:zzjx_refresh(callback)
    self:sendReq("active.zzjx.refresh",{},callback)
end

-- 至臻精选 本地服模拟直购
function socketHelper:zzjx_zgTest(product_name, callback)
    self:sendReq("active.zzjx.zgtest",{product_name=product_name},callback)
end

-- 至臻精选 选择奖励    l 第一索引  i 第二索引  r 奖励索引  c 选择奖励
function socketHelper:zzjx_set(l, i, r, c, callback)
    self:sendReq("active.zzjx.set",{l=l, i=i, r=r, c=c},callback)
end

-- 至臻精选 领奖
function socketHelper:zzjx_get(l, i, callback)
    self:sendReq("active.zzjx.get",{l=l, i=i},callback)
end

-- 玩家成就升级 t 1解锁 2成就安装 3军装安装  i 徽章id
function socketHelper:achievement_medal(t, i, callback)
    self:sendReq("achievement.achievement.medal",{t=t, i=i},callback)
end

-- 补给物资 领取奖励
function socketHelper:bjwz_task(callback)
    self:sendReq("active.bjwz.task",{},callback)
end

-- 补给物资 刷新
function socketHelper:bjwz_refresh(callback)
    self:sendReq("active.bjwz.refresh",{},callback)
end

-- 补给物资 抽奖
function socketHelper:bjwz_lottery(callback)
    self:sendReq("active.bjwz.lottery",{},callback)
end

-- 补给物资 商店
function socketHelper:bjwz_shop(i, n, callback)
    self:sendReq("active.bjwz.shop",{i=i,n=n},callback)
end

-- 补给物资 重置
function socketHelper:bjwz_reset(callback)
    self:sendReq("active.bjwz.reset",{},callback)
end

-- 女神像 刷新
function socketHelper:nsx_refresh(callback)
    self:sendReq("active.nsx.refresh",{},callback)
end

-- 女神像 商店
function socketHelper:nsx_shop(i, n, callback)
    self:sendReq("active.nsx.shop",{i=i,n=n},callback)
end

-- 女神像 抽奖
function socketHelper:nsx_lottery(n, callback)
    self:sendReq("active.nsx.lottery",{n=n},callback)
end

-- 女神像 抽奖日志
function socketHelper:nsx_log(callback)
    self:sendReq("active.nsx.log",{},callback)
end

-- 女神像 任务奖励领取
function socketHelper:nsx_task(i,callback)
    self:sendReq("active.nsx.task",{i=i},callback)
end

-- 女神像 排行榜
function socketHelper:nsx_rank(callback)
    self:sendReq("active.nsx.rank",{},callback)
end

-- 女神像 排行榜奖励
function socketHelper:nsx_reward(callback)
    self:sendReq("active.nsx.reward",{},callback)
end

-- 日常训练1 刷新
function socketHelper:rcxl1_refresh(callback)
    self:sendReq("active.rcxl1.refresh",{},callback)
end

-- 日常训练1 任务奖励
function socketHelper:rcxl1_reward(i,callback)
    self:sendReq("active.rcxl1.task",{i=i},callback)
end

-- 日常训练2 刷新
function socketHelper:rcxl2_refresh(callback)
    self:sendReq("active.rcxl2.refresh",{},callback)
end

-- 日常训练2 任务奖励
function socketHelper:rcxl2_reward(i,callback)
    self:sendReq("active.rcxl2.task",{i=i},callback)
end

-- 金色传说2 日志
function socketHelper:jscs2_log(callback)
    self:sendReq("active.jscs2.log",{},callback)
end

-- 金色传说2 抽奖
function socketHelper:jscs2_lottery(n,callback)
    self:sendReq("active.jscs2.lottery",{n=n},callback)
end

-- 金色传说2 刷新
function socketHelper:jscs2_refresh(callback)
    self:sendReq("active.jscs2.refresh",{},callback)
end

-- 金色传说2 兑换奖励
function socketHelper:jscs2_reward(callback)
    self:sendReq("active.jscs2.reward",{},callback)
end

-- 金色传说2 设置奖励
function socketHelper:jscs2_set(i1,i2,callback)
    self:sendReq("active.jscs2.set",{i1=i1,i2=i2},callback)
end

-- 金色传说2 任务
function socketHelper:jscs2_task(t,i,callback)
    self:sendReq("active.jscs2.task",{t=t,i=i},callback)
end

-- 日进斗金 刷新
function socketHelper:rjdj_refresh(callback)
    self:sendReq("active.rjdj.refresh",{},callback)
end

-- 日进斗金 领取奖励
function socketHelper:rjdj_task(i,callback)
    self:sendReq("active.rjdj.task",{i=i},callback)
end

-- 日进斗金2 刷新
function socketHelper:rjdj2_refresh(callback)
    self:sendReq("active.rjdj2.refresh",{},callback)
end

-- 日进斗金2 领取奖励
function socketHelper:rjdj2_task(i,callback)
    self:sendReq("active.rjdj2.task",{i=i},callback)
end

-- VIP优化 领取点数
function socketHelper:vipYh_reward(callback)
    self:sendReq("user.vpoint.reward",{},callback)
end

-- 资源战 刷新
function socketHelper:resourceWar_refresh(callback)
    self:sendReq("resourceFight.resourceFight.refresh",{},callback)
end

-- 资源战 战斗 "m": 1,  地图号 "i": 1,   地图块
function socketHelper:resourceWar_battle(parmTb, callback)
    local troopType = parmTb.troopType
    parmTb=GF_reqAddTroops(parmTb, troopType)
    parmTb.troopType = nil
    self:sendReq("resourceFight.resourceFight.battle", parmTb, callback)
end

-- 侦察图块 战斗 "m": 1,  地图号 "i": 1,   地图块
function socketHelper:resourceWar_detail(m, i, callback)
    self:sendReq("resourceFight.resourceFight.detail", {m=m, i=i}, callback)
end

-- 撤兵 i部队索引
function socketHelper:resourceWar_quit(i, callback)
    self:sendReq("resourceFight.resourceFight.quit", {i=i}, callback)
end

-- 购买次数 
function socketHelper:resourceWar_buytimes(u, callback)
    self:sendReq("resourceFight.resourceFight.buytimes", {u=u}, callback)
end

-- 购买vip助手
function socketHelper:resourceWar_vip(callback)
    self:sendReq("resourceFight.resourceFight.vip", {}, callback)
end

-- 资源领取 
function socketHelper:resourceWar_reward(t, m, i, ts, callback)
    self:sendReq("resourceFight.resourceFight.collect", {t=t, m=m, i=i, ts=ts}, callback)
end

-- 一键领取回收奖励
function socketHelper:resourceWar_box(callback)
    self:sendReq("resourceFight.resourceFight.box", {}, callback)
end

-- 活动 五一集字 数据刷新
function socketHelper:wyjz_refresh(callback)
    self:sendReq("active.wyjz.refresh",{},callback)
end

-- 活动 五一集字 抽奖
function socketHelper:wyjz_lottery(callback)
    self:sendReq("active.wyjz.reward",{},callback)
end

-- 活动 五一集字 兑换红包
function socketHelper:wyjz_recharge(i, callback)
    self:sendReq("active.wyjz.exchange",{i=i},callback)
end

-- 活动 五一集字 领任务奖励
function socketHelper:wyjz_task(i, callback)
    self:sendReq("active.wyjz.task",{i=i},callback)
end

-- 活动 五一集字 赠送字图
function socketHelper:wyjz_giveWord(i, uid, rid, callback)
    local itemId = "wyjz_p"..i
    if rid == nil then
        self:sendReq("active.wyjz.give",{item=itemId, ruid=uid},callback)
    else
        self:sendReq("active.wyjz.give",{item=itemId, ruid=uid, rid=rid},callback)
    end

end

-- 活动 五一集字 红包抽奖记录（跑马灯）
function socketHelper:wyjz_lotteryLog(callback)
    self:sendReq("active.wyjz.notice",{},callback)
end

-- 活动 五一集字 请求字图
function socketHelper:wyjz_requestWord(i, callback)
    local itemId = "wyjz_p"..i
    self:sendReq("active.wyjz.request",{i=itemId},callback)
end

-- 活动 五一集字 领取字图
function socketHelper:wyjz_getWord(rid, callback)
    if rid == nil then
        self:sendReq("active.wyjz.get",{},callback)
    else
        self:sendReq("active.wyjz.get",{i=rid},callback)
    end
end

-- 活动 五一集字 赠送/收取log
function socketHelper:wyjz_getLog(callback)
    self:sendReq("active.wyjz.log",{},callback)
end

-- 五一活动  刷新数据
function socketHelper:wyhd_refresh(callback)
    self:sendReq("active.wyhd.refresh",{},callback)
end

-- 五一活动 主动维修(支持多选数量)
function socketHelper:wyhd_repair(num,callback)
    self:sendReq("active.wyhd.donate",{t=1,n=num},callback)
end

-- 五一活动  一键领取维修阶段奖励
function socketHelper:wyhd_getAllLvReward(callback)
    self:sendReq("active.wyhd.lvreward",{},callback)
end

-- 五一活动 捐献（1次性全部进行捐献）
function socketHelper:wyhd_donate(callback)
    self:sendReq("active.wyhd.donate",{t=2},callback)
end

-- 五一活动  获取维修贡献榜
function socketHelper:wyhd_getRank(callback)
    self:sendReq("active.wyhd.rank",{},callback)
end

-- 五一活动 排行榜奖励
function socketHelper:wyhd_reward(callback)
    self:sendReq("active.wyhd.reward",{},callback)
end

-- 添砖加瓦 商店兑换(支持多选兑换数量)
function socketHelper:wyhd_exchange(exchangeIndex,exchangeNum,callback)
    self:sendReq("active.wyhd.shop",{i=exchangeIndex,n=exchangeNum},callback)
end

-- 钻石百宝箱  刷新数据
function socketHelper:zsbbx_refresh(callback)
    self:sendReq("active.zsbbx.refresh",{},callback)
end

-- 钻石百宝箱  存道具
function socketHelper:zsbbx_store(i,callback)
    self:sendReq("active.zsbbx.store",{num=i},callback)
end

-- 钻石百宝箱  取道具
function socketHelper:zsbbx_take(callback)
    self:sendReq("active.zsbbx.take",{},callback)
end

-- 钻石百宝箱  完成任务
function socketHelper:zsbbx_task(i,callback)
    self:sendReq("active.zsbbx.task",{idx=i},callback)
end

-- 战损补给 refresh
function socketHelper:fightC_refresh(callback)
    self:sendReq("cron.cmps.get",{},callback)
end

-- 战损补给 领取补给
function socketHelper:fightC_reward(callback)
    self:sendReq("cron.cmps.reward",{},callback)
end

-- 每日特惠礼包 刷新
function socketHelper:mrthlb_refresh(callback)
    self:sendReq("mrthlb.mrthlb.refresh",{},callback)
end

-- 每日特惠礼包 选择礼包内容
function socketHelper:mrthlb_select(i,callback)
    self:sendReq("mrthlb.mrthlb.select",{index=i},callback)
end

-- 每日特惠礼包 领取免费宝箱
function socketHelper:mrthlb_freeReward(callback)
    self:sendReq("mrthlb.mrthlb.freeReward",{},callback)
end

-- 每日特惠礼包 领取直购宝箱
function socketHelper:mrthlb_getReward(i,callback)
    self:sendReq("mrthlb.mrthlb.getReward",{rKey=i},callback)
end

-- 每日特惠礼包 直购测试
function socketHelper:mrthlb_zgTest(i,callback)
    self:sendReq("mrthlb.mrthlb.testCharge",{rKey=i},callback)
end


-- 每日登陆自选
function socketHelper:mrdlzx_refresh(callback)
    self:sendReq("active.mrdlzx.refresh",{},callback)
end

-- 每日登陆自选 选奖励
function socketHelper:mrdlzx_select(i,callback)
    local param
    if i == 1 then
        param = "r1"
    elseif i == 2 then
        param = "r2"
    else
        param = "r3"
    end
    self:sendReq("active.mrdlzx.select",{rKey=param},callback)
end

-- 每日登陆自选 拿奖励
function socketHelper:mrdlzx_getReward(callback)
    self:sendReq("active.mrdlzx.getReward",{},callback)
end

-- 一键升级建筑
function socketHelper:building_gemsdo(bid, btype, callback)
    self:sendReq("building.gemsdo", {bid=bid, buildType=btype}, callback)
end

-- 一键升级科技
function socketHelper:tech_gemsdo(tid, callback)
    self:sendReq("tech.gemsdo", {tid=tid}, callback)
end

-- 一键造船
function socketHelper:troop_gemsdo(aid, bid, nums, callback)
    self:sendReq("troop.gemsdo", {aid=aid, bid=bid, nums=nums}, callback)
end

-- 宝藏打捞 刷新
function socketHelper:bzdl_refresh(callback)
    self:sendReq("active.bzdl.refresh",{},callback)
end

-- 宝藏打捞 拿奖
function socketHelper:bzdl_getReward(i,callback)
    self:sendReq("active.bzdl.getReward",{rKey=i},callback)
end

-- 月度礼包 刷新
function socketHelper:ydlb_refresh(callback)
    self:sendReq("ydlb.ydlb.refresh",{},callback)
end

-- 月度礼包 领奖
function socketHelper:ydlb_getReward(callback)
    self:sendReq("ydlb.ydlb.getReward",{},callback)
end

-- 月度礼包 测试直购
function socketHelper:ydlb_tzg(callback)
    self:sendReq("ydlb.ydlb.testCharge",{},callback)
end

-- 赠送福袋 刷新 --add by wangdongqi [2021/06/21]
function socketHelper:zsfd_refresh(callback)
    self:sendReq("active.zsfd.refresh",{},callback)
end

-- 赠送福袋 发送 --add by wangdongqi [2021/06/21]
-- @param channelType 频道类型 1 世界 2 军团
function socketHelper:zsfd_send(channelType, callback)
    self:sendReq("active.zsfd.sendFudai",{channel = channelType},callback)
end

-- 赠送福袋 打开列表 --add by wangdongqi [2021/06/21]
-- @param pageNum 第几页 pageCount 一页显示几条
function socketHelper:zsfd_openList(channel, pageNum, pageCount, callback)
    self:sendReq("active.zsfd.fudailist",{channel = channel ,pageNum = pageNum, pageCount = pageCount},callback)
end

-- 赠送福袋 查看福袋 --add by wangdongqi [2021/06/21]
-- @param channelType 频道类型 bagkey 包ID
function socketHelper:zsfd_openLuckBag(channelType, bagKey, callback)
    self:sendReq("active.zsfd.getInfo",{channel = channelType, rKey = bagKey},callback)
end

-- 赠送福袋 领取福袋 --add by wangdongqi [2021/06/21]
-- param channelType 频道类型 bagkey 包ID
function socketHelper:zsfd_reciveLuckBag(channelType, bagKey, callback)
    self:sendReq("active.zsfd.take",{channel = channelType, rKey = bagKey},callback)
end

-- 赠送福袋 福袋任务领取 --add by wangdongqi [2021/06/21]
-- @param idx 任务条目idx
function socketHelper:zsfd_luckBagTask(idx, callback)
    self:sendReq("active.zsfd.task",{idx = idx},callback)
end

-- 赠送福袋 福袋领取 --add by wangdongqi [2021/06/21]
-- @param idx 福袋idx
function socketHelper:zsfd_luckBagReward(idx, callback)
    self:sendReq("active.zsfd.getBoxReward",{rKey = idx},callback)
end

-- 章节任务点击前往打点
function socketHelper:chaptertasks_click(idx, callback)
    self:sendReq("chaptertasks.main.click",{idx = idx},callback)
end

-- 日常训练3 刷新
function socketHelper:rcxl3_refresh(callback)
    self:sendReq("active.rcxl3.refresh",{},callback)
end
-- 请求合成工厂数据
function socketHelper:mergefactory_refresh(callback)
    self:sendReq("minigame.mergefactory.refresh",{},callback)
end

-- 日常训练3 任务奖励
function socketHelper:rcxl3_reward(i,callback)
    self:sendReq("active.rcxl3.task",{i=i},callback)
end

-- 保存合成工厂数据
function socketHelper:mergefactory_update(game, tk1, callback)
    self:sendReq("minigame.mergefactory.update",{game=game, tk1=tk1},callback)
end

-- 日常训练3 商店
function socketHelper:rcxl3_shop(i,num,callback)
    self:sendReq("active.rcxl3.shopBuy",{i=i,num=num},callback)
end

-- 提升仓库容量
function socketHelper:mergefactory_addstore(g, callback)
    self:sendReq("minigame.mergefactory.addstore",{g=g},callback)
end
-- 国庆21 商店刷新
function socketHelper:activeShop_refresh(callback)
    self:sendReq("active.activeshop.refresh",{},callback)
end

-- 国庆21 商店购买
function socketHelper:activeShop_shop(tab,idx,num,callback)
    self:sendReq("active.activeshop.shop",{tab=tab,idx=idx,num=num},callback)
end

-- 国庆21 任务刷新
function socketHelper:activeTask_refresh(callback)
    self:sendReq("active.activetask.refresh",{},callback)
end

-- 国庆21 完成任务
function socketHelper:activeTask_task(tab,idx,callback)
    self:sendReq("active.activetask.task",{tab=tab,idx=idx},callback)
end

function socketHelper:activeTask_share(callback)
    self:sendReq("active.activetask.share",{},callback)
end

-- hygd 刷新
function socketHelper:hygd_refresh(callback)
    self:sendReq("active.hygd.refresh",{},callback)
end

-- hygd 领取充值奖励
function socketHelper:hygd_getChargeReward(idx,callback)
    self:sendReq("active.hygd.getChargeReward",{idx=idx},callback)
end

-- hygd 领取登陆奖励
function socketHelper:hygd_getLoginReward(idx,callback)
    self:sendReq("active.hygd.getLoginReward",{idx=idx},callback)
end

-- hygd 领取直购奖励
function socketHelper:hygd_getGiftReward(idx,callback)
    self:sendReq("active.hygd.getGiftReward",{idx=idx},callback)
end

-- hygd 领取任务奖励
function socketHelper:hygd_getTaskReward(day,idx,callback)
    self:sendReq("active.hygd.task",{day=day,idx=idx},callback)
end

-- hygd shopping
function socketHelper:hygd_shopBuy(tap,idx,propNum,callback,num)
    self:sendReq("active.hygd.shopBuy",{tap=tap,idx=idx,propNum=propNum,num=num or 1},callback)
end

-- hygd 直购测试
-- function socketHelper:hygd_zgtest(idx,callback)
--     self:sendReq("active.hygd.testCharge",{idx=idx},callback)
-- end

-- yfqh 刷新
function socketHelper:yfqh_refresh(callback)
    self:sendReq("active.yfqh.refresh",{},callback)
end

-- yfqh 买燃油
function socketHelper:yfqh_buyoil(num,callback)
    self:sendReq("active.yfqh.buyoil",{num=num},callback)
end

-- yfqh 注入燃油
function socketHelper:yfqh_use(num,callback)
    self:sendReq("active.yfqh.use",{n=num},callback)
end

-- yfqh 使用燃油
function socketHelper:yfqh_exchangeoil(callback)
    self:sendReq("active.yfqh.exchangeoil",{},callback)
end

-- yfqh 解锁钻石奖励
function socketHelper:yfqh_unlockGem(callback)
    self:sendReq("active.yfqh.unlock",{},callback)
end

-- yfqh 领取任务奖励
function socketHelper:yfqh_task(day,tab,idx,callback)
    self:sendReq("active.yfqh.task",{day=day,tab=tab,idx=idx},callback)
end

-- yfqh 领取奖励
function socketHelper:yfqh_reward(idx,callback)
    self:sendReq("active.yfqh.reward",{idx=idx},callback)
end

-- yfqh 直购测试
function socketHelper:yfqh_test(callback)
    self:sendReq("active.yfqh.testCharge",{},callback)
end

-- 革新总结 刷新
function socketHelper:gxzj_refresh(callback)
    self:sendReq("active.gxzj.refresh",{},callback)
end

-- 革新总结 领取充值奖励
function socketHelper:gxzj_getChargeReward(idx,callback)
    self:sendReq("active.gxzj.getChargeReward",{idx=idx},callback)
end

-- 革新总结 领取进度奖励
function socketHelper:gxzj_getJinDuReward(idx,callback)
    self:sendReq("active.gxzj.getJinDuReward",{idx=idx},callback)
end

-- 革新总结 领取进度奖励
function socketHelper:gxzj_getTaskReward(idx,callback)
    self:sendReq("active.gxzj.task",{idx=idx},callback)
end


-- 战争飞艇 刷新
function socketHelper:airship_refresh(callback)
    self:sendReq("airship.opt.refresh",{},callback)
end

-- 战争飞艇 资源抽奖
function socketHelper:airship_lottery1(num, callback)
    self:sendReq("airship.opt.lottery1",{num=num},callback)
end

-- 战争飞艇 钻石抽奖
function socketHelper:airship_lottery2(p, cost, num, callback)
    self:sendReq("airship.opt.lottery2",{p=p, cost=cost, num=num},callback)
end

-- 战争飞艇 抽奖记录
function socketHelper:airship_get(callback)
    self:sendReq("lotterylog.log.get",{},callback)
end

-- 战争飞艇 领取抽奖额外奖励
function socketHelper:airship_getexrwd(callback)
    self:sendReq("airship.opt.getexrwd",{},callback)
end

-- 战争飞艇 设置基地展示飞艇
function socketHelper:airship_show(aid, callback)
    self:sendReq("airship.opt.show",{aid=aid},callback)
end

-- 战争飞艇 合成飞艇
function socketHelper:airship_coma(aid, callback)
    self:sendReq("airship.opt.coma",{aid=aid},callback)
end

-- 战争飞艇 合成武器
function socketHelper:airship_coms(sid, callback)
    self:sendReq("airship.opt.coms",{sid=sid},callback)
end

-- 战争飞艇 飞艇改造
function socketHelper:airship_update(aid, callback)
    self:sendReq("airship.opt.update",{aid=aid},callback)
end

-- 战争飞艇 科技升级
function socketHelper:airship_uptech(aid, tid, callback)
    self:sendReq("airship.opt.uptech",{aid=aid, tid=tid},callback)
end

-- 战争飞艇 装配武器
function socketHelper:airship_useweapon(aid, sid, x, y, callback)
    self:sendReq("airship.opt.useweapon",{aid=aid, sid=sid, x=x, y=y},callback)
end

-- 战争飞艇 卸下武器
function socketHelper:airship_unuseweapon(aid, sid, callback)
    self:sendReq("airship.opt.unuseweapon",{aid=aid, sid=sid},callback)
end

-- 战争飞艇 飞艇碎片分解
function socketHelper:airship_decaf(fid, num, callback)
    self:sendReq("airship.opt.decaf",{fid=fid, num=num},callback)
end

-- 战争飞艇 武器碎片分解
function socketHelper:airship_decwf(sfid, num, callback)
    self:sendReq("airship.opt.decwf",{sfid=sfid, num=num},callback)
end

-- 战争飞艇 使用或卸下皮肤
function socketHelper:airship_changeSkin(aid, skin, oType, callback)
    self:sendReq("airship.opt.useskin",{aid=aid, skin=skin, ttype=oType},callback)
end

-- 强化武器
function socketHelper:airship_upweapon(sid, callback)
    self:sendReq("airship.opt.upweapon",{sid=sid},callback)
end

-- 目标任务1领取奖励
function socketHelper:mergefactory_task1(game, tk1, callback)
    self:sendReq("minigame.mergefactory.task1",{game=game, tk1=tk1},callback)
end

-- 目标任务2领取奖励
function socketHelper:mergefactory_task2(tid, callback)
    self:sendReq("minigame.mergefactory.task2",{tid=tid},callback)
end

-- 商店购买 "id1": 2,//商店下标 "id2": 1,//物品下标 "c1": 10,//钻石消耗验证 "c2": 0,//资源消耗验证
function socketHelper:mergefactory_buy(id1, id2, c1, c2, callback)
    self:sendReq("minigame.mergefactory.buy",{id1=id1, id2=id2, c1=c1, c2=c2},callback)
end

-- 点击商店
function socketHelper:mergefactory_shop(game, tk1, callback)
    self:sendReq("minigame.mergefactory.shop",{game=game, tk1=tk1},callback)
end

-- 购买体力
function socketHelper:mergefactory_buyenergy(g, game, tk1, callback)
    self:sendReq("minigame.mergefactory.buyenergy",{g=g, game=game, tk1=tk1},callback)
end

-- 购买货币
function socketHelper:mergefactory_buySp2(buyNum, costNum, callback)
    self:sendReq("minigame.mergefactory.buysp",{g=costNum, n=buyNum},callback)
end

-- 使用道具
function socketHelper:mergefactory_usep(p, game, tk1, callback)
    self:sendReq("minigame.mergefactory.usep",{p=p, game=game, tk1=tk1},callback)
end

-- 收获道具
function socketHelper:mergefactory_addrwd(pid, game, tk1, callback)
    self:sendReq("minigame.mergefactory.addrwd",{pid=pid, game=game, tk1=tk1},callback)
end

-- 刷新商店2
function socketHelper:mergefactory_rfshop(cost, game, callback)
    self:sendReq("minigame.mergefactory.rfshop",{cost=cost, game=game},callback)
end

-- 加速生产
function socketHelper:mergefactory_speed(cost, pid, callback)
    self:sendReq("minigame.mergefactory.speedup",{cost=cost, pid=pid},callback)
end

-- 解锁物品
function socketHelper:mergefactory_unLock(cost, pid, callback)
    self:sendReq("minigame.mergefactory.clean",{cost=cost, pid=pid},callback)
end

-- 卖出物品
function socketHelper:mergefactory_sell(pid, callback)
    self:sendReq("minigame.mergefactory.sell",{num=1, pid=pid},callback)
end

--战略储备
function socketHelper:zlcb_refresh(callback)
    self:sendReq("active.zlcb.refresh",{},callback)
end
--战略储备
function socketHelper:zlcb_getRankList(callback)
    self:sendReq("active.zlcb.getranklist",{},callback)
end
--战略储备
function socketHelper:zlcb_getRankReward(callback)
    self:sendReq("active.zlcb.getrankreward",{},callback)
end

--飞艇礼包刷新
function socketHelper:ftlb_refresh(callback)
    self:sendReq("active.ftlb.refresh",{},callback)
end

--飞艇礼包任务
function socketHelper:ftlb_task(index,callBack)
    self:sendReq("active.ftlb.task",{idx=index},callBack)
end

--飞艇礼包购买
function socketHelper:ftlb_shop(idx,didx,callBack)
    self:sendReq("active.ftlb.shop",{idx=idx,d_idx=didx},callBack)
end

--领取大奖
function socketHelper:ftlb_getbigrewards(callBack)
    self:sendReq("active.ftlb.getbigrewards",{},callBack)
end

-- 卫星情报站  刷新任务 rid 刷新第几个任务 
function socketHelper:infostation_retask(rid, callback)
    self:sendReq("infostation.opt.retask",{rid=rid},callback)
end

-- 卫星情报站 初始化(点开功能，刷新或者设置情报)
function socketHelper:infostation_init(callback)
    self:sendReq("infostation.opt.init",{},callback)
end

-- 卫星情报站 领取情报奖励
function socketHelper:infostation_getrwd(idx, callback)
    self:sendReq("infostation.opt.getrwd",{idx=idx},callback)
end

-- 卫星情报站 精准度升级
function socketHelper:infostation_upalv(callback)
    self:sendReq("infostation.opt.upalv",{},callback)
end

-- 卫星情报站 精准度升级
function socketHelper:infostation_game(idx, callback)
    self:sendReq("infostation.opt.game",{idx=idx},callback)
end

-- 飞机大战  刷新
function socketHelper:planegame_refresh(callback)
    self:sendReq("active.planegame.refresh",{},callback)
end

-- 飞机大战  购买次数
function socketHelper:planegame_buy(g, callback)
    self:sendReq("active.planegame.buy",{g=g},callback)
end

-- 飞机大战  开始游戏
function socketHelper:planegame_start(callback)
    self:sendReq("active.planegame.start",{},callback)
end

-- 飞机大战  排行榜
function socketHelper:planegame_rank(callback)
    self:sendReq("active.planegame.rank",{},callback)
end

-- 飞机大战  领取任务奖励
function socketHelper:planegame_taskrwd(tid, callback)
    self:sendReq("active.planegame.taskrwd",{tid=tid},callback)
end

-- 飞机大战  领取排行榜奖励
function socketHelper:planegame_rankrwd(rk, callback)
    self:sendReq("active.planegame.rankrwd",{rk=rk},callback)
end

-- 飞机大战  每关游戏结算
function socketHelper:planegame_end(cid, s1, s2, p1, p2, r, callback)
    self:sendReq("active.planegame.end",{cid=cid, s1=s1, s2=s2, p1=p1, p2=p2, r=r},callback)
end

-- 根据玩家id返回头像信息
function socketHelper:user_getuserinfo(tuid, callback)
    self:sendReq("user.getuserinfo",{tuid=tuid},callback)
end

--历练对决 领取直购奖励
function socketHelper:experi_getzgr(idx,callback)
    self:sendReq("experi.experi.getzgr",{idx=idx},callback)
end


function socketHelper:lldj_buyGift(t,idx,zk,rdx, gem, callback)
    self:sendReq("experi.experi.buygift",{t=t,idx=idx,zk=zk,rdx=rdx,gem=gem},callback)
end

--博士科研 刷新
function socketHelper:bsky_refresh(callback)
    self:sendReq("active.bsky.refresh",{},callback)
end

--博士科研 抽奖
function socketHelper:bsky_lottery(num,callback)
    self:sendReq("active.bsky.lottery",{num=num},callback)
end

--博士科研 锁定
function socketHelper:bsky_lock(lock, callback)
    self:sendReq("active.bsky.lock",{lock=lock},callback)
end

--博士科研 取消锁定
function socketHelper:bsky_cancelLock(unlock, callback)
    self:sendReq("active.bsky.cancelLock",{unlock=unlock},callback)
end

--博士科研 领取免费奖励
function socketHelper:bsky_getfree(callback)
    self:sendReq("active.bsky.getfree",{},callback)
end

--博士科研 兑换属性
function socketHelper:bsky_exchange(id, callback)
    self:sendReq("active.bsky.exchange",{id=id},callback)
end

--博士科研 传承属性
function socketHelper:bsky_inherit(pid, aid, idx, callback)
    self:sendReq("active.bsky.inherit",{pid=pid, aid=aid, idx=idx},callback)
end


--夺宝争霸 刷新
function socketHelper:dbzb_refresh(callback)
    self:sendReq("active.dbzb.refresh",{},callback)
end

--夺宝争霸 抽奖
function socketHelper:dbzb_lottery(num, callback)
    self:sendReq("active.dbzb.lottery",{num=num},callback)
end

--夺宝争霸 记录
function socketHelper:dbzb_report(callback)
    self:sendReq("active.dbzb.report",{},callback)
end

-- 夺宝争霸 获取排行榜
function socketHelper:dbzb_ranklist(callback)
    self:sendReq("active.dbzb.ranklist",{},callback)
end

-- 夺宝争霸 购买指定骰子
function socketHelper:dbzb_buyProp(num, pid, callback)
    self:sendReq("active.dbzb.buyProp",{num=num, pid=pid},callback)
end

-- 夺宝争霸 使用指定骰子
function socketHelper:dbzb_useProp(pid, callback)
    self:sendReq("active.dbzb.useProp",{pid=pid},callback)
end

-- 夺宝争霸 排行榜领奖
function socketHelper:dbzb_rankreward(callback)
    self:sendReq("active.dbzb.rankreward",{},callback)
end

-- 夺宝争霸 抽奖机升级
function socketHelper:dbzb_levelup(callback)
    self:sendReq("active.dbzb.levelup",{},callback)
end

-- 夺宝争霸 抽奖机兑换
function socketHelper:dbzb_exchange(callback)
    self:sendReq("active.dbzb.exchange",{},callback)
end

-- 夺宝争霸 循环任务领奖
function socketHelper:dbzb_circleReward(callback)
    self:sendReq("active.dbzb.circleReward",{},callback)
end

-- 夺宝争霸 每日任务领奖
function socketHelper:dbzb_dailyReward(idx, num, callback)
    self:sendReq("active.dbzb.dailyReward",{idx=idx, num=num},callback)
end

-- 夺宝争霸 宝藏领奖
function socketHelper:dbzb_treasureReward(callback)
    self:sendReq("active.dbzb.treasureReward",{},callback)
end


-- ===============================
-- 目标任务1领取奖励
function socketHelper:zqjl_task1(game, tk1, callback)
    self:sendReq("active.zqjl.task1",{game=game, tk1=tk1},callback)
end

-- 目标任务2领取奖励
function socketHelper:zqjl_task2(tid, callback)
    self:sendReq("active.zqjl.task2",{tid=tid},callback)
end

-- 商店购买 "id1": 2,//商店下标 "id2": 1,//物品下标 "c1": 10,//钻石消耗验证 "c2": 0,//资源消耗验证
function socketHelper:zqjl_buy(id1, id2, c1, c2, callback)
    self:sendReq("active.zqjl.buy",{id1=id1, id2=id2, c1=c1, c2=c2},callback)
end

-- 点击商店
function socketHelper:zqjl_shop(game, tk1, callback)
    self:sendReq("active.zqjl.shop",{game=game, tk1=tk1},callback)
end

-- 购买体力
function socketHelper:zqjl_buyenergy(g, game, tk1, callback)
    self:sendReq("active.zqjl.buyenergy",{g=g, game=game, tk1=tk1},callback)
end

-- 购买货币
function socketHelper:zqjl_buySp2(buyNum, costNum, callback)
    self:sendReq("active.zqjl.buysp",{g=costNum, n=buyNum},callback)
end

-- 使用道具
function socketHelper:zqjl_usep(p, game, tk1, callback)
    self:sendReq("active.zqjl.usep",{p=p, game=game, tk1=tk1},callback)
end

-- 收获道具
function socketHelper:zqjl_addrwd(pid, game, tk1, callback)
    self:sendReq("active.zqjl.addrwd",{pid=pid, game=game, tk1=tk1},callback)
end

-- 刷新商店2
function socketHelper:zqjl_rfshop(cost, game, callback)
    self:sendReq("active.zqjl.rfshop",{cost=cost, game=game},callback)
end

-- 加速生产
function socketHelper:zqjl_speed(cost, pid, callback)
    self:sendReq("active.zqjl.speedup",{cost=cost, pid=pid},callback)
end

-- 解锁物品
function socketHelper:zqjl_unLock(cost, pid, callback)
    self:sendReq("active.zqjl.clean",{cost=cost, pid=pid},callback)
end

-- 卖出物品
function socketHelper:zqjl_sell(pid, callback)
    self:sendReq("active.zqjl.sell",{num=1, pid=pid},callback)
end
-- 请求合成工厂数据
function socketHelper:zqjl_refresh(callback)
    self:sendReq("active.zqjl.refresh",{},callback)
end
-- 保存合成工厂数据
function socketHelper:zqjl_update(game, tk1, callback)
    self:sendReq("active.zqjl.update",{game=game, tk1=tk1},callback)
end

-- 提升仓库容量
function socketHelper:zqjl_addstore(g, callback)
    self:sendReq("active.zqjl.addstore",{g=g},callback)
end

function socketHelper:zqjl_newtask(tid, callback)
    self:sendReq("active.zqjl.newtask",{tid=tid},callback)
end

function socketHelper:zqjl_daily(dtid, callback)
    self:sendReq("active.zqjl.daily",{dtid=dtid},callback)
end

-- 获取角色形象
function socketHelper:aum_getimg(callback)
    self:sendReq("armyuniform.aum.getimg",{},callback)
end



