-- AI部队 init
function socketHelper:aitroop_init(callback)
    self:sendReq("aitroop.aitroop.init",{},callback)
end

-- AI部队 激活经验池
function socketHelper:aitroop_actexp(callback)
    self:sendReq("aitroop.aitroop.actexp",{},callback)
end

-- AI部队 领取经验
function socketHelper:aitroop_getexp(callback)
    self:sendReq("aitroop.aitroop.getexp",{},callback)
end

-- AI部队 生产宝箱 "aid": "a20155",//消耗的部队 "i": 1//配置shipGroup中的下标
function socketHelper:aitroop_probox(aid, i, f, callback)
    self:sendReq("aitroop.aitroop.probox",{aid=aid, i=i, f=f},callback)
end

-- AI部队 生产宝箱加速 i": 1//队列下标 "c":100//加速消耗的钻石
function socketHelper:aitroop_speed(i, c, callback)
    self:sendReq("aitroop.aitroop.speed",{i=i, c=c},callback)
end

-- AI部队 领取宝箱 idx": 1//队列下标
function socketHelper:aitroop_getbox(idx, callback)
    self:sendReq("aitroop.aitroop.getbox",{idx=idx},callback)
end

-- AI部队 ai部队升级 "aid": "a601",//ai部队id "level": 1//升几级
function socketHelper:aitroop_upgrade(aid, level, callback)
    self:sendReq("aitroop.aitroop.upgrade",{aid=aid, level=level},callback)
end

-- AI部队 ai部队强化(技能升级)
function socketHelper:aitroop_aistren(aid, level, callback)
    self:sendReq("aitroop.aitroop.aistren",{aid=aid, level=level},callback)
end

-- AI部队 ai部队突破
function socketHelper:aitroop_break(aid, callback)
    self:sendReq("aitroop.aitroop.break",{aid=aid},callback)
end

-- AI部队 分解ai碎片
function socketHelper:aitroop_decpro(fid, n, callback)
    self:sendReq("aitroop.aitroop.decpro",{fid=fid, n=n},callback)
end

-- AI部队 ai部队洗练
function socketHelper:aitroop_succinct(aid, gem, callback)
    self:sendReq("aitroop.aitroop.succinct",{aid=aid, gem=gem},callback)
end

-- AI部队 替换特殊技能 "aid": "a602",//ai部队id  "s": 1//技能下标  在ai部队第四个位置里面的自然下标
function socketHelper:aitroop_exskill(aid, s, callback)
    self:sendReq("aitroop.aitroop.exskill",{aid=aid, s=s},callback)
end

-- 许愿
function socketHelper:aitroop_wish(n, callback)
    self:sendReq("aitroop.aitroop.wish",{n=n},callback)
end

-- AI部队 还原
function socketHelper:aitroop_re(t, aid, callback)
    self:sendReq("aitroop.aitroop.re",{t=t, aid=aid},callback)
end

-- 清扫海域 刷新
function socketHelper:qshy_refresh(callback)
    self:sendReq("active.qshy.refresh",{},callback)
end

-- 清扫海域 选择奖励类型并生成地图
function socketHelper:qshy_init(i, callback)
    self:sendReq("active.qshy.init",{i=i},callback)
end

-- 清扫海域 商店 i 索引 n 数量
function socketHelper:qshy_shop(i, n, callback)
    self:sendReq("active.qshy.shop",{i=i, n=n},callback)
end

-- 清扫海域 领取任务奖励
function socketHelper:qshy_task(i, callback)
    self:sendReq("active.qshy.task",{i=i},callback)
end

-- 清扫海域 领取清扫奖励
function socketHelper:qshy_get(callback)
    self:sendReq("active.qshy.get",{},callback)
end

-- 清扫海域 领牌
function socketHelper:qshy_do(parmTb, callback)
    parmTb=GF_reqAddTroops(parmTb, G_FIGHT_TYPE_QSHY)
    self:sendReq("active.qshy.do", parmTb,callback)
end

-- 清扫海域 翻牌
function socketHelper:qshy_go(x, y, callback)
    self:sendReq("active.qshy.go",{x=x, y=y},callback)
end

-- 精英战舰 刷新模块数据
function socketHelper:eliteShipRefresh(callback)
    self:sendReq("eliteShip.eliteShip.refresh",{},callback)
end

-- 精英战舰 战舰升星
function socketHelper:eliteShipStarRise(callback,fleetKey)
    self:sendReq("eliteShip.eliteShip.upgrade",{t=fleetKey},callback)
end

-- 精英战舰 装备技能
function socketHelper:eliteShipEquipSkill(callback,group,skill)
    self:sendReq("eliteShip.eliteShip.skill",{g=group,s=skill},callback)
end

-- 精英战舰 卸载技能
function socketHelper:eliteShipTakeOffSkill(callback,group)
    self:sendReq("eliteShip.eliteShip.unset",{g=group},callback)
end

-- 大洋补给舰 刷新
function socketHelper:dybjj_refresh(callback)
    self:sendReq("dybjj.dybjj.refresh",{},callback)
end

-- 大洋补给舰 领奖
function socketHelper:dybjj_reward(i, callback)
    self:sendReq("dybjj.dybjj.reward",{i=i},callback)
end

-- 大洋补给舰 购买
function socketHelper:dybjj_buy(i, callback)
    self:sendReq("dybjj.dybjj.buy",{i=i},callback)
end

-- 跳过支付渠道，直接调用服务器支付接口，本地直购测试用，线上无效
function socketHelper:test_pay_zg(callback, product_name, gold_num)
    local odder_id=base.serverTime
    local platform="platform"
    self:sendReq("dybjj.dybjj.processorder",{odder_id=odder_id, platform=platform, product_name=product_name, gold_num=gold_num},callback)
end

-- 异星怪兽 怪兽信息
function socketHelper:alienMonsterInfo(callback,id)
    self:sendReq("alienmonster.monster.getmonster",{monsterId=id},callback)
end

-- 异星怪兽 购买体力
function socketHelper:alienMonsterBuy(callback,cost)
    self:sendReq("alienmonster.monster.buy",{g=cost},callback)
end

-- 异星怪兽 搜索怪兽
function socketHelper:alienMonsterSearch(callback,lv,t)
    self:sendReq("alienmonster.monster.search",{lv=lv,t=t},callback)
end

-- 异星怪兽 攻打怪兽
function socketHelper:alienMonsterAttack(callback,still,targetid,monsterId,fleetinfo,hero,equip,plane,sequipSkill,at,times)
    local tb={still=still,targetid=targetid,monsterId=monsterId,fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,attackTimes=times}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_KD)
    self:sendReq("troop.attack.monster",tb,callback)
end

-- 军团集结 集结列表
function socketHelper:fireLandGatherList(callback)
    self:sendReq("fireland.gather.list",{},callback)
end

-- 军团集结 集结创建or加入
function socketHelper:fireLandGatherCreate(callback,targetid,tidx,slot,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    -- self:sendReq("fireland.gather.create",{targetid=targetid,tidx=tidx,slot=slot,fleetinfo=fleet,hero=hero,equip=equip,plane=plane,sequipSkill=equipSkill,at=aiTroop,heroList=heroList},callback)
end

-- 军团集结 集结解散
function socketHelper:fireLandGatherDissolve(callback)
    self:sendReq("fireland.gather.dissolve",{},callback)
end

-- 军团集结 集结退出
function socketHelper:fireLandGatherQuit(callback)
    self:sendReq("fireland.gather.quit",{},callback)
end

-- 军团集结 集结踢人
function socketHelper:fireLandGatherRemove(callback,tuid)
    self:sendReq("fireland.gather.remove",{tuid=tuid},callback)
end

-- 军团集结 集结事件
function socketHelper:fireLandGatherEvent(callback)
    self:sendReq("fireland.gather.getEvents",{},callback)
end

-- 军团集结 部队详情
function socketHelper:fireLandGatherTroopInfo(callback,uid)
    self:sendReq("fireland.gather.troopsInfo",{uid=uid},callback)
end

-- 军团集结 刷新模块数据（船，将领，超级装备，ai部队）
function socketHelper:fireLandGatherTroopSync(callback)
    self:sendReq("fireland.gather.sync",{},callback)
end

-- 军团集结 大队伍出征列表
function socketHelper:fireLandGatherGetQueues(callback)
    self:sendReq("fireland.gather.getqueues",{},callback)
end

-- 军团集结 大队伍出征加速
function socketHelper:fireLandGatherSpeedUp(callback,gems)
    self:sendReq("fireland.gather.speed",{gems=gems},callback)
end

-- 军团集结 个人单独出征加速
function socketHelper:fireLandGatherPersonalSpeedUp(callback,slot,gems)
    self:sendReq("fireland.gather.pspeed",{slot=slot,gems=gems},callback)
end

-- 军团集结 异常队列检测
function socketHelper:fireLandGatherErrorCheck(callback,slot)
    self:sendReq("troop.common.repair",{slot=slot},callback)
end

-- 火焰岛 终结者列表
function socketHelper:fireLandKillerList(callback)
    self:sendReq("fireland.gather.getkillers",{},callback)
end

-- 火焰岛 军团伤害排行榜
function socketHelper:fireLandDmgRankA(callback)
    self:sendReq("fireland.gather.admgrank",{},callback)
end

-- 火焰岛 兑换材料
function socketHelper:fireLandExchange(callback,idx,n,aid)
    self:sendReq("fireland.gather.exchange",{idx=idx,n=n,aid=aid},callback)
end

-- 火焰岛 初始化
function socketHelper:fireLandInit(callback)
    self:sendReq("fireland.gather.init",{},callback)
end

-- 火焰岛 全体战报
function socketHelper:fireLandReportList(callback)
    self:sendReq("fireland.gather.getreports",{},callback)
end

-- 火焰岛 军团伤害排行榜领奖
function socketHelper:fireLandADmgRankReward(callback,rk)
    self:sendReq("fireland.gather.getarwd",{rk=rk},callback)
end

-- 海域科技 军团科技初始化
function socketHelper:domainTechInit(callback)
    self:sendReq("territory.tech.info",{},callback)
end

-- 海域科技 军团科技 兑换公海币
function socketHelper:domainTechExchange(callback,n)
    self:sendReq("territory.tech.exseacoin",{n=n},callback)
end

-- 海域科技 军团科技升级
function socketHelper:domainTechLevelUp(callback,tid)
    self:sendReq("territory.tech.levelup",{tid=tid},callback)
end

-- 海域科技 军团科技加速
function socketHelper:domainTechSpeedUp(callback,tid,n,pn)
    self:sendReq("territory.tech.speed",{tid=tid,n=n,pn=pn},callback)
end

-- 海域科技 个人核心科技 初始化
function socketHelper:domainTechPersonInit(callback)
    self:sendReq("user.personalcore.init",{},callback)
end

-- 海域科技 个人核心科技 升级
function socketHelper:domainTechPersonLevelUp(callback,cid)
    self:sendReq("user.personalcore.levelup",{cid=cid},callback)
end

-- 海域科技 个人核心科技 激活
function socketHelper:domainTechPersonActive(callback,cid)
    self:sendReq("user.personalcore.usetech",{cid=cid},callback)
end

-- 海域科技 个人核心装备 装备
function socketHelper:domainTechPersonEquip(callback,eid,p)
    self:sendReq("user.personalcore.setequip",{eid=eid,p=p},callback)
end

-- 海域科技 个人核心装备 卸下
function socketHelper:domainTechPersonTakeOff(callback,p)
    self:sendReq("user.personalcore.unsetequip",{p=p},callback)
end

-- 海域科技 个人核心装备 升级
function socketHelper:domainTechPersonEquipUp(callback,eid)
    self:sendReq("user.personalcore.upequip",{eid=eid},callback)
end

-- 攻打错误目标 记录日志
function socketHelper:attackPosErrorLog(callback,land)
    self:sendReq("map.errlog",{land=land},callback)
end

-- 军装 模块初始化
function socketHelper:armyUniformInit(callback)
    self:sendReq("armyuniform.aum.init",{},callback)
end

-- 军装 解锁预设方案
function socketHelper:armyUniformUnlockPlan(callback,id)
    self:sendReq("armyuniform.aum.unlock",{id=id},callback)
end

-- 军装 选择预设方案
function socketHelper:armyUniformSelectPlan(callback,sid)
    self:sendReq("armyuniform.aum.usesuit",{sid=sid},callback)
end

-- 军装 升级
-- aid：唯一key
function socketHelper:armyUniformUpgrade(callback,aid)
    self:sendReq("armyuniform.aum.levelup",{aid=aid},callback)
end

-- 军装 升阶
-- aid：唯一key
function socketHelper:armyUniformBreak(callback,aid)
    self:sendReq("armyuniform.aum.upaum",{aid=aid},callback)
end

-- 军装 锁定军装
function socketHelper:armyUniformLock(callback,aid)
    self:sendReq("armyuniform.aum.lock",{aid=aid},callback)
end

-- 军装 一键锁定完美军装
function socketHelper:armyUniformLockOneKey(callback)
    self:sendReq("armyuniform.aum.easylock",{},callback)
end

-- 军装 解锁军装
function socketHelper:armyUniformUnLock(callback,aid)
    self:sendReq("armyuniform.aum.unlockaum",{aid=aid},callback)
end

-- 军装 装备、卸下军装
-- sid：预设方案id 
-- act：1=装备 2=卸下
function socketHelper:armyUniformEquip(callback,sid,act,aid)
    self:sendReq("armyuniform.aum.setaum",{sid=sid,act=act,aid=aid},callback)
end

-- 军装 分解军装
function socketHelper:armyUniformDecompose(callback,aid,q)
    self:sendReq("armyuniform.aum.compose",{aid=aid,q=q},callback)
end

-- 军装 属性继承
function socketHelper:armyUniformInherit(callback,a,b)
    self:sendReq("armyuniform.aum.inherit",{a=a,b=b},callback)
end

-- 军装 抽奖（zh这个参数是玩法整合独有的，有值的话有把所有免费抽奖次数用光）
function socketHelper:armyUniformLottery(callback,n,free,g,zh)
    local paramTb = {n=n,free=free,g=g}
    if zh == true then
        paramTb.zh = 1
    end
    self:sendReq("armyuniform.aum.lottery",paramTb,callback)
end

-- 军装 开箱子
function socketHelper:armyUniformBox(callback)
    self:sendReq("armyuniform.aum.getbox",{},callback)
end

-- 军装 抽奖记录
function socketHelper:armyUniformGetLog(callback)
    self:sendReq("armyuniform.aum.getlog",{},callback)
end

-- 军装 解锁形象
function socketHelper:armyUniformImageUnlock(callback,id)
    self:sendReq("armyuniform.aum.unlockim",{id=id},callback)
end

-- 军装 设置形象
function socketHelper:armyUniformImageSet(callback,id)
    self:sendReq("armyuniform.aum.setimg",{id=id},callback)
end

-- 军装 获取某个玩家的军装和形象数据
function socketHelper:armyUniformUserData(callback,uid)
    self:sendReq("armyuniform.aum.archatinfo",{uid=uid},callback)
end

-- 活动 猎杀海怪 初始化
function socketHelper:lshg_refresh(callback)
    self:sendReq("active.lshg.refresh",{},callback)
end

-- 活动 猎杀海怪 抽奖
function socketHelper:lshg_lottery(callback,n,b,i)
    self:sendReq("active.lshg.lottery",{n=n,b=b,i=i},callback)
end

-- 活动 猎杀海怪 结束猎杀boss
function socketHelper:lshg_lotteryFinish(callback)
    self:sendReq("active.lshg.finish",{},callback)
end

-- 活动 猎杀海怪 抽奖日志
function socketHelper:lshg_lotteryLog(callback)
    self:sendReq("active.lshg.log",{},callback)
end

-- 活动 名将成双 购买
function socketHelper:acMjcsSocketBuy(callback,i,n)
    self:sendReq("active.mjcs.shop",{i=i,n=n},callback)
end

--活动 名将成双 领各种奖励  t -- 1登陆 2充值 3任务
function socketHelper:acMjcsSocketTask(t,callback,i)
    self:sendReq("active.mjcs.reward",{t=t, i=i},callback)
end

-- 活动 名将成双 刷新
function socketHelper:mjcs_refresh(callback)
    self:sendReq("active.mjcs.refresh",{},callback)
end

-- 活动 名将成双 直购测试
function socketHelper:mjcs_zgtest(product_name, callback)
    self:sendReq("active.mjcs.zgtest",{product_name=product_name},callback)
end

-- 活动 名将成双 直购奖励领取
function socketHelper:mjcs_zgreward(i, callback)
    self:sendReq("active.mjcs.zgreward",{i=i},callback)
end

-- 塔防 刷新
function socketHelper:towerDefence_refresh(callback)
    self:sendReq("minigame.towerDefence.refresh",{},callback)
end

-- 塔防 开始游戏 "i": 1 关卡   "d": 1 难度
function socketHelper:towerDefence_start(i,d,callback)
    self:sendReq("minigame.towerDefence.start",{i=i, d=d},callback)
end

-- 塔防 结束游戏 i 关卡, d 难度, s 星数 失败传0, f 阵型 校验用 暂时不用传
function socketHelper:towerDefence_end(i,d,s,f,callback)
    self:sendReq("minigame.towerDefence.end",{i=i,d=d,s=s,f=f},callback)
end

-- 塔防 领奖
function socketHelper:towerDefence_reward(i,d,callback)
    self:sendReq("minigame.towerDefence.reward",{i=i, d=d},callback)
end

-- 塔防 塔设置 i 塔id   t  塔类型
function socketHelper:towerDefence_set(i,t,callback)
    self:sendReq("minigame.towerDefence.set",{i=i, t=t},callback)
end

-- 塔防 塔解锁 i 塔id
function socketHelper:towerDefence_unlock(i,callback)
    self:sendReq("minigame.towerDefence.unlock",{i=i},callback)
end

-- 塔防 记录引导步骤
function socketHelper:towerDefence_guide(i,callback)
    self:sendReq("minigame.towerDefence.guide",{i=i, v=3},callback)
end

-- 塔防 领每日登录奖励
function socketHelper:getKxdlljTDDialyReward(callback)
    self:sendReq("minigame.towerDefence.acreward",{},callback)
end

-- 塔防 领登录阶段结束后的可选奖励 i 第几个大奖
function socketHelper:getKxdlljTDSelectReward(callback, i)
    self:sendReq("minigame.towerDefence.select",{i=i},callback)
end

--塔防 挂机奖励领取 isShow == 1 奖励展示   不传的话就是领奖
function socketHelper:towerDefence_collectReward(isShow, callback)
    if isShow == nil then -- 领奖
        self:sendReq("minigame.towerDefence.gethookrewards",{},callback)
    else -- 奖励展示
        self:sendReq("minigame.towerDefence.gethookrewards",{isshow=isShow},callback)
    end
end

-- 活动 周年集运 数据刷新
function socketHelper:znjy_refresh(callback)
    self:sendReq("active.znjy.refresh",{},callback)
end

-- 活动 周年集运 抽奖
function socketHelper:znjy_lottery(callback)
    self:sendReq("active.znjy.reward",{},callback)
end

-- 活动 周年集运 兑换红包
function socketHelper:znjy_recharge(callback)
    self:sendReq("active.znjy.exchange",{},callback)
end

-- 活动 周年集运 领任务奖励
function socketHelper:znjy_task(i, callback)
    self:sendReq("active.znjy.task",{i=i},callback)
end

-- 活动 周年集运 赠送字图
function socketHelper:znjy_giveWord(i, uid, rid, callback)
    local itemId = "znjy_p"..i
    if rid == nil then
        self:sendReq("active.znjy.give",{item=itemId, ruid=uid},callback)
    else
        self:sendReq("active.znjy.give",{item=itemId, ruid=uid, rid=rid},callback)
    end

end

-- 活动 周年集运 红包抽奖记录（跑马灯）
function socketHelper:znjy_lotteryLog(callback)
    self:sendReq("active.znjy.notice",{},callback)
end

-- 活动 周年集运 请求字图
function socketHelper:znjy_requestWord(i, callback)
    local itemId = "znjy_p"..i
    self:sendReq("active.znjy.request",{i=itemId},callback)
end

-- 活动 周年集运 领取字图
function socketHelper:znjy_getWord(rid, callback)
    if rid == nil then
        self:sendReq("active.znjy.get",{},callback)
    else
        self:sendReq("active.znjy.get",{i=rid},callback)
    end
end

-- 活动 周年集运 赠送/收取log
function socketHelper:znjy_getLog(callback)
    self:sendReq("active.znjy.log",{},callback)
end

-----------以下为平台战----------
--平台战初始化数据
function socketHelper:platWarInit(callback)
    self:sendReq("crossplatwar.crossinit",{},callback)
end

--平台战报名
--param type: 1是NB赛，2是SB赛
function socketHelper:platWarSign(type,callback)
    self:sendReq("crossplatwar.apply",{join=type},callback)
end

--平台战设置部队
--line：1，2，3场次部队 fleetinfo：部队
function socketHelper:platWarSetinfo(line,fleetinfo,aName,hero,clear,callback,equip,plane,sequipSkill,at)
    local tb={line=line,fleetinfo=fleetinfo,aName=aName,hero=hero,clear=clear,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    tb=GF_reqAddTroops(tb,G_troopType_platWarTroop1-1+line)
    self:sendReq("crossplatwar.setinfo",tb,callback)
end

--设置策略和出阵顺序
-- strategy={1，2，3} 策略值
-- line   ={3,2,1} 每只部队出阵顺序
function socketHelper:platWarSetstrategy(line,strategy,callback)
    self:sendReq("crossplatwar.setstrategy",{line=line,strategy=strategy},callback)
end

--平台战对阵表
function socketHelper:platWarSchedule(callback)
    self:sendReq("crossplatwar.schedule",{},callback)
end

--平台战献花
-- matchId，本期平台战id "matchId":"b319"
-- detailId，matchId_第几轮_g+第几场 "detailId":"b319_6_g1"
-- joinUser，用户Id
function socketHelper:platWarBet(matchId,detailId,joinUser,callback,idx,plat)
    self:sendReq("crossplatwar.bet",{matchId=matchId,detailId=detailId,joinUser=joinUser,idx=idx,plat=plat},callback)
end

--平台战献花领奖
-- matchId，本期平台战id "matchId":"b319"
-- detailId，matchId_第几轮_g+第几场 "detailId":"b319_6_g1"
-- joinUser，用户Id
-- type，1 大师，2 精英
function socketHelper:platWarGetbetreward(matchId,detailId,joinUser,type,callback)
    self:sendReq("crossplatwar.getbetreward",{matchId=matchId,detailId=detailId,joinUser=joinUser,jointype=type},callback)
end

--平台战购买物品
-- matchId，本期平台战id "matchId":"b319"
-- sType，"pShopItems" or aShopItems 普通商店或者精品商店
-- tId，对应配置表的下标Id
function socketHelper:platWarBuy(matchId,sType,tId,callback)
    self:sendReq("crossplatwar.buy",{matchId=matchId,sType=sType,tId=tId},callback)
end

--平台战积分明细
function socketHelper:platWarRecord(callback)
    self:sendReq("crossplatwar.record",{},callback)
end

--平台战战斗记录
-- bid 比赛Id
-- round 第几轮
-- pos  每轮的第几场 g1 g3
-- inning 三局比赛的第几场
function socketHelper:platWarReport(bid,round,pos,inning,callback)
    self:sendReq("crossplatwar.report",{bid=bid,round=round,pos=pos,inning=inning},callback)
end

------------------ 平台战新增 ------------------
-- 平台战 获取竞拍数据
function socketHelper:platWarAuctionInit(callback)
    self:sendReq("crossplatwar.lserver.getauction",{},callback)
end

-- 平台战 竞拍
function socketHelper:platWarAuctionBuy(callback,id,gem,buy)
    self:sendReq("crossplatwar.lserver.auction",{id=id,gem=gem,buy=buy},callback)
end

-- 平台战 集训
function socketHelper:platWarTraining(callback,id)
    self:sendReq("crossplatwar.lserver.levelup",{id=id},callback)
end

-- 平台战 集训重置
function socketHelper:platWarTrainingReset(callback,id)
    self:sendReq("crossplatwar.lserver.reset",{id=id},callback)
end

-- 平台战 声势比拼
function socketHelper:platWarMomentumList(callback)
    self:sendReq("crossplatwar.lserver.momentumlist",{},callback)
end

-- 平台战 声势任务领奖
function socketHelper:platWarMomentumReward(callback,g,id)
    self:sendReq("crossplatwar.lserver.tkrwd",{g=g,id=id},callback)
end

-- 平台战 参赛名单
function socketHelper:platWarMemberList(callback,plat)
    self:sendReq("crossplatwar.lserver.getplatusers",{plat=plat},callback)
end

-- 平台战 个人竞拍记录
function socketHelper:platWarAuctionRecord(callback)
    self:sendReq("crossplatwar.lserver.pauctionlog",{},callback)
end

-- 平台战 获取平台战独立IP
function socketHelper:platWarGetIp(callback)
    self:sendReq("crossplatwar.lserver.geturl",{},callback)
end

-----------以上为平台战----------

-- 活动 万人团购 数据刷新
function socketHelper:wrtg_refresh(callback)
    self:sendReq("active.wrtg.refresh",{},callback)
end

-- 活动 万人团购 买道具
function socketHelper:wrtg_buy(i, n, callback)
    self:sendReq("active.wrtg.shop",{i=i, n=n},callback)
end

-- 活动 万人团购 领取积分奖励
function socketHelper:wrtg_rechargeReward(i, callback)
    self:sendReq("active.wrtg.reward",{i=i},callback)
end

-- 活动 万人团购 领钻石
function socketHelper:wrtg_getGem(n, callback)
    self:sendReq("active.wrtg.gems",{n=n},callback)
end

-- 活动 万人团购 个人购买记录
function socketHelper:wrtg_getLog(callback)
    self:sendReq("active.wrtg.log",{},callback)
end

-- 活动 宝石精准转置 刷新
function socketHelper:bsjzzz_refresh(callback)
    self:sendReq("active.bsjzzz.refresh",{},callback)
end

-- 活动 宝石精准转置 转置
function socketHelper:bsjzzz_wash(j, a, q, callback)
    self:sendReq("active.bsjzzz.succinct",{j=j, a=a, q=q},callback)
end

-- 活动 宝石精准转置 保存
function socketHelper:bsjzzz_save(j, callback)
    self:sendReq("active.bsjzzz.save",{j=j},callback)
end

-- 活动 宝石精准转置 转置记录
function socketHelper:bsjzzz_log(callback)
    self:sendReq("active.bsjzzz.log",{},callback)
end

-- 活动 金色传说 刷新
function socketHelper:jscs_refresh(callback)
    self:sendReq("active.jscs.refresh",{},callback)
end

-- 活动 金色传说 抽奖log
function socketHelper:jscs_log(callback)
    self:sendReq("active.jscs.log",{},callback)
end

-- 活动 金色传说 抽奖
function socketHelper:jscs_lottery(num, useProp, callback)
    self:sendReq("active.jscs.lottery",{n=num, b=useProp},callback)
end

-- 活动 金色传说 进度奖励
function socketHelper:jscs_select(tag, callback)
    if tag == nil then
        tag = 1
    end
    self:sendReq("active.jscs.reward",{i=tag},callback)
end

-- 活动 金色传说 领任务奖励
function socketHelper:jscs_task(taskIndex, callback)
    self:sendReq("active.jscs.task",{i=taskIndex},callback)
end

-- 狗牌收集 数据刷新
function socketHelper:gpsj_refresh(callback)
    self:sendReq("gpsj.gpsj.refresh",{},callback)
end

-- 狗牌收集 直购测试
function socketHelper:gpsj_zgTest(product_name, callback)
    self:sendReq("gpsj.gpsj.zgtest",{product_name=product_name},callback)
end

-- 狗牌收集 领积分奖励
function socketHelper:gpsj_getReward(groupIndex, itemIndex, callback)
    self:sendReq("gpsj.gpsj.reward",{p=groupIndex, i=itemIndex},callback)
end

-- 狗牌收集 商城兑换
function socketHelper:gpsj_gpsjShop(groupIndex, itemIndex, num, callback)
    self:sendReq("gpsj.gpsj.shop",{p=groupIndex, i=itemIndex, n=num},callback)
end

-- 狗牌收集 选择奖励类型
function socketHelper:gpsj_gpsjSelect(p, i, callback)
    self:sendReq("gpsj.gpsj.select",{p=p, i=i},callback)
end

-- 狗牌收集 领取直购奖励
function socketHelper:gpsj_getChargeReward(p, callback)
    self:sendReq("gpsj.gpsj.get",{p=p},callback)
end

-- 活动 高效还原 刷新
function socketHelper:gxhy_refresh(callback)
    self:sendReq("active.gxhy.refresh",{},callback)
end

-- 活动 高效还原 领箱子奖励
function socketHelper:gxhy_getBoxReward(i, callback)
    self:sendReq("active.gxhy.reward",{i=i},callback)
end

-- 活动 高效还原 领任务奖励
function socketHelper:gxhy_task(i, callback)
    self:sendReq("active.gxhy.task",{i=i},callback)
end

-- 火线补给 刷新活动数据
function socketHelper:supplyShop_refresh(callback)
    self:sendReq("supplyshop.shop.get",{},callback)
end

-- 火线补给 刷新商品
function socketHelper:supplyShop_refreshShop(costGem, callback)
    self:sendReq("supplyshop.shop.refresh",{cost=costGem},callback)
end

-- 火线补给 兑换
function socketHelper:supplyShop_exchange(id1, id2, callback)
    self:sendReq("supplyshop.shop.exc",{id1=id1, id2=id2},callback)
end

-- 活动 牛气冲天 刷新
function socketHelper:nqct_refresh(callback)
    self:sendReq("active.nqct.refresh",{},callback)
end

-- 活动 牛气冲天 喂养
function socketHelper:nqct_feed(num, callback)
    self:sendReq("active.nqct.use",{n=num},callback)
end

-- 活动 牛气冲天 解锁特别奖励
function socketHelper:nqct_unlock(callback)
    self:sendReq("active.nqct.unlock",{},callback)
end

-- 活动 牛气冲天 领取等级奖励
function socketHelper:nqct_getReward(rewardIndex, callback)
    self:sendReq("active.nqct.reward",{i=rewardIndex},callback)
end

-- 活动 金牛踏蹄 刷新
function socketHelper:jntt_refresh(callback)
    self:sendReq("active.jntt.refresh",{},callback)
end

-- 活动 金牛踏蹄 领任务奖励
function socketHelper:jntt_getTaskReward(day, groupIndex, taskIndex, callback)
    self:sendReq("active.jntt.reward",{d=day, t=groupIndex, i=taskIndex},callback)
end

-- 活动 金牛踏蹄 领宝箱奖励
function socketHelper:jntt_getBoxReward(callback)
    self:sendReq("active.jntt.box",{},callback)
end

-- 活动 小试牛刀 刷新
function socketHelper:xsnd_refresh(callback)
    self:sendReq("active.xsnd.refresh",{},callback)
end

-- 至臻精选2 刷新
function socketHelper:zzjx2_refresh(callback)
    self:sendReq("active.zzjx2.refresh",{},callback)
end

-- 至臻精选2 本地服模拟直购
function socketHelper:zzjx2_zgTest(product_name, callback)
    self:sendReq("active.zzjx2.zgtest",{product_name=product_name},callback)
end

-- 至臻精选2 选择奖励    l 第一索引  i 第二索引  r 奖励索引  c 选择奖励
function socketHelper:zzjx2_set(l, i, r, c, callback)
    self:sendReq("active.zzjx2.set",{l=l, i=i, r=r, c=c},callback)
end

-- 至臻精选2 领奖
function socketHelper:zzjx2_get(l, i, callback)
    self:sendReq("active.zzjx2.get",{l=l, i=i},callback)
end

-- 保存德国打点事件的数据
function socketHelper:setGerEventLog(logTb, callback)
    self:sendReq("dadian.dd.set",{log=logTb},callback)
end

-- 抵抗叛军 初始化（个人数据）
function socketHelper:defenceEnemyUserInit(callback)
    self:sendReq("defenceenemy.get.getp",{},callback)
end

-- 抵抗叛军 初始化（军团数据）
function socketHelper:defenceEnemyAllianceInit(callback)
    self:sendReq("defenceenemy.get.geta",{},callback)
end

-- 抵抗叛军 开启抵抗叛军
function socketHelper:defenceEnemyOpen(callback)
    self:sendReq("defenceenemy.set.open",{},callback)
end

-- 抵抗叛军 拉取军团成员的简要战斗数据
function socketHelper:defenceEnemyGetAllianceData(bid,callback)
    self:sendReq("defenceenemy.get.getstatus",{bid=bid},callback)
end

-- 抵抗叛军 撤回协防部队
function socketHelper:defenceEnemyCallBackTroops(callback)
    self:sendReq("defenceenemy.set.cancel",{},callback)
end

-- 抵抗叛军 遣返协防部队
function socketHelper:defenceEnemyReturnTroops(callback)
    self:sendReq("defenceenemy.set.refuse",{},callback)
end

-- 抵抗叛军 领取个人奖励
function socketHelper:defenceEnemyGetPersonalScoreAward(index, callback)
    self:sendReq("defenceenemy.set.prwd",{idx=index},callback)
end

-- 抵抗叛军 批量领取个人积分奖励
function socketHelper:defenceEnemyBatchGetPersonalScoreAward(callback)
    self:sendReq("defenceenemy.set.pallrwd",{},callback)
end

-- 抵抗叛军 领取军团任务奖励
function socketHelper:defenceEnemyGetAllianceTaskAward(taskIndex, callback)
    self:sendReq("defenceenemy.set.atask",{idx=taskIndex},callback)
end

-- 抵抗叛军 领取军团积分奖励
function socketHelper:defenceEnemyGetAllianceScoreAward(boxIndex, callback)
    self:sendReq("defenceenemy.set.ascore",{idx=boxIndex},callback)
end

-- 抵抗叛军 查看某人协防部队
function socketHelper:getDefenceEnemyOtherHelpTroops(uid, callback)
    self:sendReq("defenceenemy.get.gethelp",{tid=uid},callback)
end

-- 抵抗叛军 设置部队（p是4的话是协防，hid是要协防的人的uid）
function socketHelper:defenceEnemySetTroops(troopIndex,bid,hid,fleetinfo,hero,callback,equip,plane,sequipSkill,at)
    local tb={bid=bid,hid=hid,p=troopIndex,fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at}
    tb=GF_reqAddTroops(tb,G_troopType_defenceEnemy_troop1-1+troopIndex)
    self:sendReq("defenceenemy.set.settroops",tb,callback)
end

-- 抵抗叛军 设置部队战斗顺序
function socketHelper:defenceEnemySaveTroopsOrder(line,callback)
    self:sendReq("defenceenemy.set.setpos",{pos=line},callback)
end

-- 抵抗叛军 排行榜数据
function socketHelper:defenceEnemyGetRankData(bid, callback)
    self:sendReq("defenceenemy.get.arank",{bid=bid},callback)
end

-- 抵抗叛军 获取全部战报
function socketHelper:defenceEnemyGetReports(bid, callback)
    self:sendReq("defenceenemy.get.report",{bid=bid},callback)
end

-- 抵抗叛军 获取某封战报的详细内容
function socketHelper:defenceEnemyGetlogContent(reportId,callback)
    self:sendReq("defenceenemy.get.rdetail",{id=reportId},callback)
end

-- 抵抗叛军 更新能设置部队的数量
function socketHelper:defenceEnemyRefreshTroops(callback)
    self:sendReq("defenceenemy.get.sytroops",{},callback)
end

-- 远征军优化 领取远征宝箱奖励
function socketHelper:expeditionGetBoxReward(boxKey, callback)
    self:sendReq("expedition.stage",{sid=boxKey},callback)
end

-- 军团礼包 获取联盟礼物初始化数据
function socketHelper:allianceGiftInit(pNum, pCount, callback)
    self:sendReq("alliancegift.alliancebox.list",{pageNum=pNum, pageCount=pCount},callback)
end

-- 军团礼包 删除记录
function socketHelper:allianceGiftLogDelete(callback)
    self:sendReq("alliancegift.alliancebox.clear",{},callback)
end

-- 军团礼包 领取某一等级的军团等级礼包奖励
function socketHelper:allianceGiftGetLvReward(lv, callback)
    self:sendReq("alliancegift.alliancebox.getBigBox",{},callback)
end

-- 军团礼包 领取联盟礼物
function socketHelper:allianceGiftGetGiftReward(gIndex, callback)
    self:sendReq("alliancegift.alliancebox.getReward",{index=gIndex},callback)
end

-- 军团礼包 领取信息雷达集结宝箱
function socketHelper:allianceGiftGetAllreward(callback)
    self:sendReq("alliancegift.alliancebox.allreward",{acType="hylb"},callback)
end

-- 军团礼包 隐藏个人购买信息
function socketHelper:hideSelfInfo(hide, callback)
    self:sendReq("alliancegift.alliancebox.setHide",{isHide=hide},callback)
end

-- 副官兑换 使用万能碎片兑换相应副官
function socketHelper:exchangeAdjByProp(adjId, propNum, callback)
    self:sendReq("hero.exchangeadjutant",{adjid=adjId, num=propNum},callback)
end

-- 欧米伽小队 数据初始化
function socketHelper:omegaTeamRefresh(callback)
    self:sendReq("omg.opt.get",{},callback)
end

-- 欧米伽小队 购买攻击次数
function socketHelper:omegaTeamBuyAttack(callback)
    self:sendReq("omg.opt.buyatt",{},callback)
end

-- 获取本周的伤害排行数据
function socketHelper:omegaTeamGetThisWeekRank(callback)
    self:sendReq("omg.opt.getrank",{},callback)
end

-- 获取上周的伤害排行数据
function socketHelper:omegaTeamGetLastWeekRank(callback)
    self:sendReq("omg.opt.lastrank",{},callback)
end

-- 欧米伽小队 领取排行奖励
function socketHelper:omegaTeamGetRankReward(rewardBid, callback)
    self:sendReq("omg.opt.rankreward",{bid=rewardBid},callback)
end
--------------------------------------------------------------------------------
-- ************** 前端登录之后需要显示的数据大融合，此接口不准其它地方使用 **************
function socketHelper:getAllNeedModuleData(callback, paramTb)
    self:sendReq("mdata.get.m",paramTb,callback)
end

-- ************** 前端登录之后需要显示的数据大融合2，此接口不准其它地方使用 **************
function socketHelper:getAllNeedModuleData2(callback, paramTb)
    self:sendReq("mdata.get.m2",paramTb,callback)
end

-- ************** 前端登录之后需要显示的数据大融合3，此接口不准其它地方使用 **************
function socketHelper:getAllNeedModuleData3(callback, paramTb)
    self:sendReq("mdata.get.m3",paramTb,callback)
end
--------------------------------------------------------------------------------

-- 配件反应堆 初始化
function socketHelper:reactorRefresh(callback)
    self:sendReq("accessory.reactor.refresh",{},callback)
end

-- 配件反应堆 升级
function socketHelper:reactorLevelUp(callback)
    self:sendReq("accessory.reactor.levelup",{},callback)
end

-- 配件反应堆 培养
function socketHelper:reactorFoster(callback, att, n, ftype)
    self:sendReq("accessory.reactor.foster",{att=att, n=n, ftype=ftype},callback)
end

-- 配件反应堆 改造
function socketHelper:reactorUpgrade(callback)
    self:sendReq("accessory.reactor.upgrade",{},callback)
end

-- 超级装备科技 新增初始化接口（此接口后端会处理解锁逻辑）
function socketHelper:superEquipTechInit(callback)
    self:sendReq("sequip.redequip.inittech",{},callback)
end

-- 首充翻倍 [add by wangdongqi 2021/06/25]
function socketHelper:scfb_refresh(callback)
    self:sendReq("active.fcd.refresh",{},callback)
end
-- 副官轮盘 刷新 add by wangdongqi [2021/07/01]
function socketHelper:fglp_refresh(callback)
    self:sendReq("active.fglp.refresh",{},callback)
end
-- 异星入侵
function socketHelper:yxrq_refresh(callback)
    self:sendReq("active.yxrq.refresh",{},callback)
end
--异星入侵 任务
function socketHelper:yxrq_Task(idx, callback)
    self:sendReq("active.yxrq.task",{idx = idx},callback)
end
-- 副官轮盘 抽奖 add by wangdongqi [2021/07/01]
function socketHelper:fglp_draw(isTen, callback) -- isTen 是否是十连 0 是单次 1是十连
    self:sendReq("active.fglp.draw",{isTen = isTen},callback)
end
-- 副官轮盘 领取充值奖励 add by wangdongqi [2021/07/01]
function socketHelper:fglp_getChargeReward(rKey, callback)
    self:sendReq("active.fglp.getChargeReward",{rKey = rKey},callback)
end

-- 副官轮盘 领取抽奖进度奖励 add by wangdongqi [2021/07/01]
function socketHelper:fglp_getDrawReward(rKey, callback)
    self:sendReq("active.fglp.getDrawReward",{rKey = rKey},callback)
end
--团结礼包 刷新 [add by wangdongqi 2021/07/12]
function socketHelper:tjlb_refresh(callback)
    self:sendReq("tjlb.tjlb.refresh",{},callback)
end

-- 团结礼包 测试直购
function socketHelper:tjlb_tzg(callback, rkey)
    self:sendReq("tjlb.tjlb.testCharge",{rkey = rkey},callback)
end

-- 团结礼包 领取
function socketHelper:tjlb_take(callback, rkey)
    self:sendReq("tjlb.tjlb.getReward",{rKey = rkey},callback)
end

--一键加入军团 请求军团 [add by wangdongqi 2021/08/12]
function socketHelper:alliance_recommend(callback)
    self:sendReq("alliance.checkcommend",{},callback)
end

-- 潜艇巡逻（爬塔英雄） 初始化
function socketHelper:towerMissionRefresh(callback)
    self:sendReq("minigame.towermission.refresh",{},callback)
end

-- 潜艇巡逻（爬塔英雄） 完成关卡
function socketHelper:towerMissionFinish(callback,eid)
    self:sendReq("minigame.towermission.finish",{eid=eid},callback)
end

-- 潜艇巡逻（爬塔英雄） 章节宝箱
-- o:章节id
function socketHelper:towerMissionBoxReward(callback,o,idx)
    self:sendReq("minigame.towermission.reward",{o=o,idx=idx},callback)
end

--一键加入军团 拒绝 [add by wangdongqi 2021/08/12]
function socketHelper:alliance_refuse(callback, aid)
    self:sendReq("alliance.refuse",{aid = aid},callback)
end

----叛军来袭相关请求  add by wangdongqi [2021/08/18]
-- 叛军入侵 排行榜
function socketHelper:pjlx_rankingList(callback)
    self:sendReq("active.pjlx.rankingList",{},callback)
end
--营救行动新增
--营救行动  刷新 [add by wangdongqi 2021/09/04]
function socketHelper:yjxd_refresh(callback)
    self:sendReq("active.yjxd.refresh",{},callback)
end
-- 叛军来袭 捐献  "xrqd_a1": 1,//荷花灯  "xrqd_a2": 1//金鱼灯
function socketHelper:pjlx_donate(paramL,rid,callback)
    self:sendReq("active.pjlx.fire",{l=paramL,rid=rid},callback)
end
-- 叛军来袭 商店兑换
function socketHelper:pjlx_exchange(id,num,callback)
    self:sendReq("active.pjlx.exchange",{id=id,num=num},callback)
end

--营救行动 随机船 [add by wangdongqi 2021/09/04]
function socketHelper:yjxd_showShip(callback,isstart, gems)
    self:sendReq("active.yjxd.showShip",{isstart = isstart,  gems = gems},callback)
end

-- 叛军来袭 商店
function socketHelper:pjlx_shop(callback)
    self:sendReq("active.pjlx.shop",{},callback)
end

-- 叛军来袭 任务
function socketHelper:pjlx_tasks(callback)
    self:sendReq("active.pjlx.tasks",{},callback)
end

-- 叛军来袭 任务列表3中购买礼包或者领取奖励
function socketHelper:pjlx_t3(idx,n,callback)
    self:sendReq("active.pjlx.t3",{idx=idx,n=n},callback)
end
---叛军来袭相关结束

--营救行动  选船 [add by wangdongqi 2021/09/04]
function socketHelper:yjxd_selectShip(callback, idx)
    self:sendReq("active.yjxd.selectShip",{idx = idx},callback)
end

--营救行动 宝箱点随机 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_stepCell(callBack,fid, aid,cid)
    self:sendReq("active.yjxd.stepCell", {fid = fid, aid = aid, cid = cid},callBack)
end

--营救行动 出征打架 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_battle(callBack,aid,cid, hero, fleetinfo)
    self:sendReq("active.yjxd.battle", {aid = aid, cid = cid,hero = hero, fleetinfo = fleetinfo},callBack)
end

--营救行动 排行榜 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_ranklist(callBack)
    self:sendReq("active.yjxd.getRankList", {},callBack)
end

--营救行动 排行榜领奖 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_ranklistReward(callBack, themeId)
    self:sendReq("active.yjxd.getRankListRewards", {themeId = themeId},callBack)
end

--营救行动 商店购买 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_shopBuy(callBack, idx,shipId)
    self:sendReq("active.yjxd.shopBuy", {idx = idx, shipId =shipId},callBack)
end

--营救行动 宝箱点物品选择 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_selectItem(callBack, idx)
    self:sendReq("active.yjxd.selectItem", {idx = idx},callBack)
end

--营救行动 战斗后物品选择 [add by wangdongqi 2021/09/11]
function socketHelper:yjxd_selectReward(callBack, idx)
    self:sendReq("active.yjxd.selectReward", {idx = idx},callBack)
end

--营救行动 任务领奖
function socketHelper:yjxd_task(idx, callback)
    self:sendReq("active.yjxd.task",{idx = idx},callback)
end

--营救行动 复活
function socketHelper:yjxd_fuhuo(callback)
    self:sendReq("active.yjxd.fuhuo",{},callback)
end
------------------- 战机革新 begin -------------------
--使用战机革新中的主动技能
function socketHelper:usePlaneNewSkill(sid,callback)
    -- print("使用战机革新中的主动技能",requestStr)
    self:sendReq("plane.newskill.useSkill",{sid = sid},callback)
end

--战机革新的新技能升级(研究)
function socketHelper:planeNewSkillUpgrade(sid,callback)
    -- print("战机革新的新技能升级(研究)",requestStr)
    self:sendReq("plane.newskill.upgrade",{sid = sid},callback)
end

--战机革新取消技能升级(研究)
function socketHelper:planeNewSkillCancelUpgrade(sid,callback)
    -- print("战机革新取消技能升级(研究)",requestStr)
    self:sendReq("plane.newskill.cancelUp",{sid = sid},callback)
end

--战机革新加速技能升级(研究)
function socketHelper:planeNewSkillSpeedUpgrade(sid,callback)
    -- print("战机革新加速技能升级(研究)",requestStr)
    self:sendReq("plane.newskill.speedup",{sid = sid},callback)
end

--战机革新技能立即研究
function socketHelper:planeNewSkillSpeedUpgradeImme(sid,callback)
    -- print("战机革新技能立即研究",requestStr)
    self:sendReq("plane.newskill.gemsdo",{sid = sid},callback)
end

-- 战机革新第四个主动技能设置防守部队
function socketHelper:planeNewSkillSetDefense(data,callback)
    -- print("战机革新技能立即研究",requestStr)
    self:sendReq("troop.setzjgxdefense",data,callback)
end
------------------- 战机革新 end -------------------
--火线补给中限时兑换 刷新
function socketHelper:xsdh_refresh(callback)
    self:sendReq("active.xsdh.refresh",{},callback)
end

--火线补给中限时兑换 商店购买
function socketHelper:xsdh_shopbuy(callback, idx, num)
    self:sendReq("active.xsdh.shop",{idx = idx, num =num},callback)
end

--火线补给中限时兑换 火线补给界面兑换
function socketHelper:xsdh_exchange(callback, idx)
    self:sendReq("active.xsdh.exc",{idx = idx},callback)
end
--军装工坊 刷新
function socketHelper:jzgf_refresh(callback)
    self:sendReq("active.jzgf.refresh",{},callback)
end

--军装工坊 商店购买
function socketHelper:jzgf_shopBuy(callback, idx, num, cost)
    self:sendReq("active.jzgf.shop",{idx = idx, num = num , cost = cost},callback)
end

--军装工坊 任务领取
function socketHelper:jzgf_task(callback, g, idx)
    self:sendReq("active.jzgf.task",{g = g, idx = idx},callback)
end

--军装工坊 合成
function socketHelper:jzgf_comp(callback, idx, num)
    self:sendReq("active.jzgf.comp",{idx = idx, num = num},callback)
end
------------------- 幸运骰子 -------------------
-- 活动 幸运骰子 活动数据初始化
function socketHelper:xytz_initData(callback)
    self:sendReq("active.xytz.refresh",{},callback)
end

-- 活动 幸运骰子 扔骰子
function socketHelper:xytz_throwDice(callback)
    self:sendReq("active.xytz.touzi",{},callback)
end

-- 活动 幸运骰子 领当前阶段奖励
function socketHelper:xytz_getReward(callback)
    self:sendReq("active.xytz.reward",{},callback)
end

-- 活动 幸运骰子 刷新本轮奖励   gemdo: 是否用钻石 ，0 不用，1用
function socketHelper:xytz_resetReward(callback, useGem)
    self:sendReq("active.xytz.refreshRewards",{gemdo=useGem},callback)
end

-- 活动 幸运骰子 放弃本轮挑战
function socketHelper:xytz_restartChallenge(callback)
    self:sendReq("active.xytz.giveup",{},callback)
end

-- 活动 幸运骰子 继续挑战（胜利之后不领奖，到本轮下一个阶段）
function socketHelper:xytz_continue(callback)
    self:sendReq("active.xytz.jixu",{},callback)
end

--钻石花牌 刷新
function socketHelper:zshp_refresh(callback)
    self:sendReq("active.zshp.refresh",{},callback)
end

--钻石花牌 翻牌
function socketHelper:zshp_flipcard(callback,idx)
    self:sendReq("active.zshp.fanpai",{idx = idx},callback)
end

--钻石花牌 重新开始
function socketHelper:zshp_rebegin(callback)
    self:sendReq("active.zshp.rebegin",{},callback)
end

--钻石花牌 开始
function socketHelper:zshp_begin(callback)
    self:sendReq("active.zshp.begin",{},callback)
end

--钻石花牌 钻石领取
function socketHelper:zshp_getGems(callback)
    self:sendReq("active.zshp.getReward",{},callback)
end

--钻石花牌 购买两张卡
function socketHelper:zshp_buycards(callback)
    self:sendReq("active.zshp.buyPai",{},callback)
end

-- 福利折扣 刷新
function socketHelper:flzk_refresh(callback)
    self:sendReq("active.flzk.refresh",{},callback)
end
-- 福利折扣 任务领取
function socketHelper:flzk_task(callback,  idx)
    self:sendReq("active.flzk.task",{idx = idx},callback)
end
-- 福利折扣 得到折扣商品
function socketHelper:flzk_getDis(callback)
    self:sendReq("active.flzk.getdiscount",{},callback)
end
-- 福利折扣 购买道具
function socketHelper:flzk_buy(callback,  idx)
    self:sendReq("active.flzk.buy",{idx = idx},callback)
end

-- 活动 点亮飞艇 刷新
function socketHelper:dlft_refresh(callback)
    self:sendReq("active.dlft.refresh",{},callback)
end

-- 活动 点亮飞艇 领任务奖励
function socketHelper:dlft_task(idx, callback)
    self:sendReq("active.dlft.task",{idx=idx},callback)
end

-- 活动 点亮飞艇 点亮图片
function socketHelper:dlft_lightPic(callback)
    self:sendReq("active.dlft.light",{},callback)
end

-- 活动 点亮飞艇 点亮图片的log
-- function socketHelper:dlft_lightLog(callback)
--     self:sendReq("active.dlft.lightLog",{},callback)
-- end

-- 活动 点亮飞艇 领取拼图完成后的奖励
function socketHelper:dlft_getBigReward(callback)
    self:sendReq("active.dlft.getbigrewards",{},callback)
end

-- 活动 点亮飞艇 领取充值奖励
function socketHelper:dlft_getChargeReward(idx, callback)
    self:sendReq("active.dlft.getChargeReward",{idx=idx},callback)
end

-- 活动 点亮飞艇 直购测试
function socketHelper:dlft_testCharge(idx, callback)
    self:sendReq("active.dlft.testCharge",{idx=idx},callback)
end

-- 军阵 刷新
function socketHelper:armyFormation_refresh(callback)
    self:sendReq("junzhen.junzhen.refresh",{},callback)
end

-- 军阵 升级某个旗帜
function socketHelper:armyFormation_upgrade(idx, callback)
    self:sendReq("junzhen.junzhen.updatelv",{idx=idx},callback)
end

-- 军阵 批量升级旗帜
function socketHelper:armyFormation_upgradeAll(callback)
    self:sendReq("junzhen.junzhen.updatealllv",{},callback)
end

-- 军阵 拆解旗帜
function socketHelper:armyFormation_unload(idx, callback)
    self:sendReq("junzhen.junzhen.chaijie",{idx=idx},callback)
end

-- 军阵 拆解所有旗帜
function socketHelper:armyFormation_unloadAll(callback)
    self:sendReq("junzhen.junzhen.chaijieall",{},callback)
end

-- 军阵 兑换道具
function socketHelper:armyFormation_exchangeItem(callback, num)
    self:sendReq("junzhen.junzhen.exchangeitem",{num=num},callback)
end

-- 军阵 装配印记
function socketHelper:armyFormation_wear(idx, qizhi, callback)
    self:sendReq("junzhen.junzhen.holdyinji",{idx=idx, qizhi=qizhi},callback)
end

-- 军阵 阵势上锁
function socketHelper:armyFormation_lock(idx, status, callback)
    self:sendReq("junzhen.junzhen.lockzhenshi",{idx=idx, status=status},callback)
end

-- 军阵 阵势属性随机
function socketHelper:armyFormation_wash(callback)
    self:sendReq("junzhen.junzhen.randzhenshi",{},callback)
end

-- 军阵 选择预设方案
function socketHelper:armyFormation_selectPlan(callback,sid)
    self:sendReq("junzhen.junzhen.selectJunzhen",{s1=sid},callback)
end

-- 军阵 阵势属性替换
function socketHelper:armyFormation_replaceZhenshiAtt(callback)
    self:sendReq("junzhen.junzhen.savezhenshi",{},callback)
end

-- 跨服军演 初始化
function socketHelper:crossDrillInit(callback)
    self:sendReq("crossmilitary.opt.refresh",{},callback)
end

-- 跨服军演 排行榜
function socketHelper:crossDrillRank(callback,rk1,rk2)
    self:sendReq("crossmilitary.opt.getrank",{rk1=rk1,rk2=rk2},callback)
end

-- 跨服军演 购买挑战次数
function socketHelper:crossDrillBuyTimes(callback, gems)
    self:sendReq("crossmilitary.opt.buyattack",{gems=gems},callback)
end

-- 跨服军演 商店购买
function socketHelper:crossDrillShopBuy(callback,id,n,cost)
    self:sendReq("crossmilitary.opt.shop",{id=id,n=n,cost=cost},callback)
end

-- 跨服军演 商店初始化
function socketHelper:crossDrillShopInit(callback)
    self:sendReq("crossmilitary.opt.initshop",{},callback)
end

-- 跨服军演 请求挑战列表
function socketHelper:crossDrillGetUserList(callback)
    self:sendReq("crossmilitary.opt.search",{},callback)
end

-- 跨服军演 设置部队
function socketHelper:crossDrillSetTroop(callback,idx,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={idx=idx,fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb,G_FIGHT_TYPE_crossDrill1-1+idx)
    self:sendReq("crossmilitary.opt.settroops",tb,callback)
end

-- 跨服军演 请求部队信息
function socketHelper:crossDrillGetTroop(callback)
    self:sendReq("crossmilitary.opt.gettroops",{},callback)
end

-- 跨服军演 请求其它玩家部队信息
function socketHelper:crossDrillGetOtherTroop(callback,id)
    self:sendReq("crossmilitary.opt.viewu",{id=id},callback)
end

-- 跨服军演 挑战玩家
function socketHelper:crossDrillBattle(callback,tuid,rank,order)
    self:sendReq("crossmilitary.opt.attack",{tuid=tuid,rank=rank,order=order},callback)
end

-- 跨服军演 换一批
function socketHelper:crossDrillRefreshUser(callback)
    self:sendReq("crossmilitary.opt.change",{},callback)
end

-- 跨服军演 领取代币
function socketHelper:crossDrillGetCoin(callback)
    self:sendReq("crossmilitary.opt.getscore",{},callback)
end

-- 跨服军演 获取参赛服务器
function socketHelper:crossDrillServerList(callback)
    self:sendReq("crossmilitary.opt.crosscfg",{},callback)
end

-- 2022年愚人节 数据刷新
function socketHelper:yrj_refresh(callback)
    self:sendReq("active.foolday2022.refresh",{},callback)
end

-- 2022年愚人节 领充值奖励
function socketHelper:yrj_getChargeReward(giftId, callback)
    self:sendReq("active.foolday2022.getChargeReward",{idx=giftId},callback)
end

-- 2022年愚人节 翻牌
function socketHelper:yrj_turnCard(cardIndex, callback)
    self:sendReq("active.foolday2022.opencard",{idx=cardIndex},callback)
end

-- 2022年愚人节 刷新奖池奖励
function socketHelper:yrj_refreshRewardPool(poolType, callback)
    self:sendReq("active.foolday2022.selectpool",{idx=poolType},callback)
end

-- 2022年愚人节 直购测试
function socketHelper:yrj_testCharge(giftId, callback)
    self:sendReq("active.foolday2022.testCharge",{idx=giftId},callback)
end

-------------------- 协同指挥 --------------------
-- 协同指挥 刷新数据
function socketHelper:coordination_refresh(callback)
    -- self:sendReq("active.coordination.refresh",{},callback)
end

-- 协同指挥 升级格子
function socketHelper:coordination_upLvCell(cellId, callback)
    self:sendReq("coordination.opt.uptroops",{p=cellId},callback)
end

-- 协同指挥 消耗奖励魂魄
function socketHelper:coordination_costSoul(soulTb, propTb, callback)
    self:sendReq("coordination.opt.center",{sid=soulTb, pid=propTb},callback)
end
-------------------------------------------------

-- 补给舰科技新增
--	补给舰科技刷新
function socketHelper:tenderTech_refresh(callback)
    self:sendReq("tender.tendertech.refresh",{},callback)
end

-- 	升级补给舰科技
function socketHelper:tenderTech_uptech(callback, idx)
    self:sendReq("tender.tendertech.uptech",{idx = idx},callback)
end

--	生产补给舰科技道具
function socketHelper:tenderTech_produce(callback, pid)
    self:sendReq("tender.tendertech.produce",{pid = pid},callback)
end

--取消补给舰科技道具生产
function socketHelper:tenderTech_cancelproduce(callback, idx)
    self:sendReq("tender.tendertech.cancelproduce",{idx = idx},callback)
end

--	获取生产补给舰科技道具奖励
-- isall 是否全部领取 全部领取发1 不是全部领取不发
function socketHelper:tenderTech_getReward(callback, idx, isall)
    if isall == nil then
        self:sendReq("tender.tendertech.getReward",{idx = idx},callback)
    else
        self:sendReq("tender.tendertech.getReward",{idx = idx, isall =isall},callback)
    end
end

-- 补给科技使用道具加速
function socketHelper:tenderTech_useSpeedUpProp(qid, pid, num, callback)
    self:sendReq("tender.tendertech.speedupByItem",{qid = qid, pid = pid, num=num},callback)
end

-- 道具宝箱升级
function socketHelper:propUpgrade(callback,pid,num)
    self:sendReq("prop.exchange",{pid=pid,num=num},callback)
end

-- 活动复活节探宝 刷新
function socketHelper:fhjtb_refresh(callback)
    self:sendReq("active.fhjtb.refresh",{},callback)
end

-- 活动复活节探宝 领登录任务奖励
function socketHelper:fhjtb_task(taskIndex, callback, getAll)
    self:sendReq("active.fhjtb.getLoginReward",{idx=taskIndex, auto=getAll},callback)
end

-- 活动复活节探宝 扔骰子
function socketHelper:fhjtb_throwDice(throwType, targetNum, callback)
    self:sendReq("active.fhjtb.randDice",{rand_type=throwType, dice_v=targetNum},callback)
end

-- 活动复活节探宝 领取进度奖励
function socketHelper:fhjtb_scheduleReward(callback, stageNum)
    self:sendReq("active.fhjtb.getJinduReward",{idx=stageNum},callback)
end

-- 活动复活节探宝 直购测试接口
function socketHelper:fhjtb_testCharge(callback, price)
    self:sendReq("active.fhjtb.testCharge",{idx=price},callback)
end

-- 活动复活节探宝 领成就任务奖励
function socketHelper:fhjtb_getTaskR(callback, taskType, idx)
    self:sendReq("active.fhjtb.taskreward",{id=taskType, idx=idx},callback)
end

-- 活动复活节探宝 成就大奖
function socketHelper:fhjtb_getAchiBigR(callback)
    self:sendReq("active.fhjtb.bigreward",{},callback)
end


-- 新版军团融合器 初始化
function socketHelper:newBestMixerInit(callback)
    self:sendReq("amixernew.opt.refresh",{},callback)
end

-- 新版军团融合器 上架货品
function socketHelper:newBestMixerAddProp(callback,g,idx,n,cost)
    self:sendReq("amixernew.opt.setshop",{g=g,idx=idx,n=n,cost=cost},callback)
end

-- 新版军团融合器 分解、出售
function socketHelper:newBestMixerSale(callback,g,idx,n)
    self:sendReq("amixernew.opt.mix",{g=g,idx=idx,n=n},callback)
end

-- 新版军团融合器 兑换
function socketHelper:newBestMixerBuy(callback,g,idx,n,cost)
    self:sendReq("amixernew.opt.exchange",{g=g,idx=idx,n=n,cost=cost},callback)
end

-- 新版军团融合器 求助
function socketHelper:newBestMixerNeedHelp(callback,g,idx)
    self:sendReq("amixernew.opt.rq",{g=g,idx=idx},callback)
end

-- 新版军团融合器 该商品的求助信息
function socketHelper:newBestMixerHelpInfo(callback,g,idx)
    self:sendReq("amixernew.opt.rqinfo",{g=g,idx=idx},callback)
end

-- 新版军团融合器 兑换日志
function socketHelper:newBestMixerLog(callback)
    self:sendReq("amixernew.opt.exlog",{},callback)
end

------------------- 新版军团集结开始 -------------------

-- 新版军团集结 发起集结
function socketHelper:armyGatherCreate(callback,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    local troopsTb={targetid=targetid,tidx=tidx,idx=idx,fleetinfo=fleet,hero=hero,equip=equip,plane=plane,sequipSkill=equipSkill,at=aiTroop,heroList=heroList}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_armyGather)
    self:sendReq("infostation.opt.gather",troopsTb,callback)
end

-- 新版军团集结 队伍列表
function socketHelper:armyGatherList(callback)
    self:sendReq("infostation.opt.gatherlist",{},callback)
end

-- 新版军团集结 队伍数据
function socketHelper:armyGatherDetail(callback,guid)
    self:sendReq("infostation.opt.detail",{guid=guid},callback)
end

-- 新版军团集结 踢出队员
function socketHelper:armyGatherRemovePartner(callback,mid)
    self:sendReq("infostation.opt.remove",{mid=mid},callback)
end

-- 新版军团集结 解散队伍
function socketHelper:armyGatherDissolveTeam(callback)
    self:sendReq("infostation.opt.dissolve",{},callback)
end

-- 新版军团集结 队员退出
function socketHelper:armyGatherExit(callback,guid)
    self:sendReq("infostation.opt.quit",{guid=guid},callback)
end

-- 新版军团集结 购买体力
function socketHelper:armyGatherBuyEnergy(callback,g)
    self:sendReq("infostation.opt.buyenergy",{g=g},callback)
end

-- 新版军团集结 加速
function socketHelper:armyGatherSpeedUp(callback,usegem)
    self:sendReq("infostation.opt.speed",{usegem=usegem},callback)
end

-- 新版军团集结 战报获取其他人战损数据
function socketHelper:armyGatherOtherDamage(callback,gid)
    self:sendReq("infostation.opt.getbtdetail",{gid=gid},callback)
end

-- 新版军团集结 全军团的集结队列
function socketHelper:armyGatherGetQueue(callback)
    self:sendReq("infostation.opt.getqueues",{},callback)
end
------------------- 新版军团集结结束 -------------------

-- 海盗商人 初始化
function socketHelper:supplyShop_pirateInit(callback)
    self:sendReq("supplyshop.pmerchant.refresh",{},callback)
end

-- 海盗商人 购买
function socketHelper:supplyShop_pirateBuy(callback,gp,tab,idx,num)
    self:sendReq("supplyshop.pmerchant.buy",{gp=gp,tab=tab,idx=idx,num=num},callback)
end

-- 活动 军团宴会 刷新
function socketHelper:allianceDinner_refresh(callback)
    self:sendReq("active.allianceDinner.refresh",{},callback)
end

-- 活动 军团宴会 请求料理
function socketHelper:allianceDinner_requireFood(fid, callback)
    self:sendReq("active.allianceDinner.helpStart",{idx=fid},callback)
end

-- 活动 军团宴会 撤销自己的请求
function socketHelper:allianceDinner_cancelRequireFood(fID, callback)
    self:sendReq("active.allianceDinner.helpCancel",{idx=fid},callback)
end

-- 活动 军团宴会 军团求助list
function socketHelper:allianceDinner_helpList(callback)
    self:sendReq("active.allianceDinner.helpList",{},callback)
end

-- 活动 军团宴会 设置宴会开启时间
function socketHelper:allianceDinner_setOpenTime(timeStr, callback)
    self:sendReq("active.allianceDinner.setnotice",{noticeTime=timeStr},callback)
end

-- 活动 军团宴会 制作料理
function socketHelper:allianceDinner_cook(fid, callback)
    self:sendReq("active.allianceDinner.cook",{idx=fid},callback)
end

-- 活动 军团宴会 捐献料理
function socketHelper:allianceDinner_donateFood(fid, callback, donateNum)
    self:sendReq("active.allianceDinner.donate",{idx=fid, num=donateNum},callback)
end

-- 活动 军团宴会 赠送料理
function socketHelper:allianceDinner_giveFood(idx, callback, helpVersion)
    self:sendReq("active.allianceDinner.give",{idx=idx, version=helpVersion},callback)
end

-- 活动 军团宴会 领每日任务奖励
function socketHelper:allianceDinner_task(taskIndex, callback)
    self:sendReq("active.allianceDinner.task",{idx=taskIndex},callback)
end

-- 活动 军团宴会 开启宴会
function socketHelper:allianceDinner_openDinner(callback)
    self:sendReq("active.allianceDinner.startDinner",{},callback)
end

-- 活动 军团宴会 进入宴会
function socketHelper:allianceDinner_enterDinner(callback)
    self:sendReq("active.allianceDinner.joinDinner",{},callback)
end

-- 活动 军团宴会 食用料理
function socketHelper:allianceDinner_eatFood(fID, callback)
    self:sendReq("active.allianceDinner.eatDinner",{},callback)
end

-- 活动 军团宴会 同意别人的碰杯请求
function socketHelper:allianceDinner_agreeCheerReq(uid, callback)
    self:sendReq("active.allianceDinner.cheers",{targetUid=uid},callback)
end

-- 活动 军团宴会 向别人发送碰杯请求
function socketHelper:allianceDinner_sendCheerReq(uid, callback)
    self:sendReq("active.allianceDinner.cheersApply",{targetUid=uid},callback)
end

-- 活动 军团宴会 获取军团晚宴内容
function socketHelper:allianceDinner_getAllianceDinnerInfo(callback)
    self:sendReq("active.allianceDinner.getDinnerInfo",{},callback)
end

-- 活动 龙舟竞赛 刷新
function socketHelper:lzjs_refresh(callback)
    self:sendReq("active.lzjs.get",{},callback)
end

-- 活动 龙舟竞赛 领进度宝箱奖励
function socketHelper:lzjs_getBoxReward(boxIndex, callback)
    self:sendReq("active.lzjs.receive",{rid=boxIndex},callback)
end

-- 活动 龙舟竞赛 使用活动道具
function socketHelper:lzjs_useItem(itemIndex, num, callback, zid, daid)
    self:sendReq("active.lzjs.use",{acp=itemIndex, num=num, zid=zid, daid=daid},callback)
end

-- 活动 龙舟竞赛 购买道具礼包
function socketHelper:lzjs_buyProp(shopIndex, num, callback)
    self:sendReq("active.lzjs.buy",{sid=shopIndex, num=num},callback)
end

-- 活动 龙舟竞赛 获取排行数据
function socketHelper:lzjs_getRank(callback)
    self:sendReq("active.lzjs.rank",{},callback)
end

-- 活动 龙舟竞赛 任务领奖
function socketHelper:lzjs_task(idx,callback)
    self:sendReq("active.lzjs.task",{idx = idx},callback)
end

-- 金牛踏蹄 本地服模拟直购
function socketHelper:jntt_zgTest(product_name, callback)
    self:sendReq("active.jntt.zgtest",{product_name=product_name},callback)
end

--奋起直追
function socketHelper:fqzz_refresh(callback)
    self:sendReq("active.fqzz.refresh",{},callback)
end

function socketHelper:fqzz_task(callback,idx)
    self:sendReq("active.fqzz.task",{idx=idx},callback)
end

function socketHelper:fqzz_upgrade(callback,idx)
    self:sendReq("active.fqzz.upgrade",{idx=idx},callback)
end

function socketHelper:fqzz_testCharge(callback,idx)
    self:sendReq("active.fqzz.testCharge",{idx=idx},callback)
end

function socketHelper:fqzz_getGiftReward(callback,idx)
    self:sendReq("active.fqzz.getGiftReward",{idx=idx},callback)
end

--登录基金 刷新
function socketHelper:dljj_refresh(callback)
    self:sendReq("dybjj.dljj.refresh",{},callback)
end

--登录基金 测试直购
function socketHelper:dljj_testCharge(idx,parStr,callback)
    self:sendReq("dybjj.dljj.testCharge",{idx=idx,produt_name=parStr},callback)
end

--登录基金 领取奖励
function socketHelper:dljj_reward(idx,callback)
    self:sendReq("dybjj.dljj.reward",{idx=idx},callback)
end

--擦拭阵型 刷新
function socketHelper:cszx_refresh(callback)
    self:sendReq("active.cszx.refresh",{},callback)
end

--擦拭阵型 抽奖
function socketHelper:cszx_lottery(type,num,callback)
    self:sendReq("active.cszx.lottery",{type=type,num=num},callback)
end

--擦拭阵型 宝箱领奖
function socketHelper:cszx_boxReward(callback)
    self:sendReq("active.cszx.boxReward",{},callback)
end

--擦拭阵型 任务领奖
function socketHelper:cszx_taskReward(fundType,idx,callback)
    self:sendReq("active.cszx.taskReward",{fundtype=fundType,idx=idx},callback)
end

--擦拭阵型 直购测试
function socketHelper:cszx_testCharge(produt_name,callback)
    self:sendReq("active.cszx.testCharge",{product_name=produt_name},callback)
end

--全民抢购 刷新
function socketHelper:qmqg_refresh(callback)
    self:sendReq("active.qmqg.refresh",{},callback)
end

--全民抢购 领奖
function socketHelper:qmqg_bagReward(idx,callback)
    self:sendReq("active.qmqg.bagReward",{idx=idx},callback)
end

--全民抢购 任务奖励
function socketHelper:qmqg_taskReward(idx,callback)
    self:sendReq("active.qmqg.taskReward",{idx=idx},callback)
end

--全民抢购 测试充值
function socketHelper:qmqg_testCharge(product_name,callback)
    self:sendReq("active.qmqg.testCharge",{product_name=product_name},callback)
end

-- 配件精炼 排行榜
function socketHelper:pjjl_rankList(callback)
    self:sendReq("active.pjjl.ranklist",{},callback)
end

-- 配件精炼 领取进度奖励
function socketHelper:pjjl_numReward(callback,id)
    self:sendReq("active.pjjl.numreward",{id=id},callback)
end

-- 配件精炼 领取排行奖励
function socketHelper:pjjl_rankReward(callback,rank)
    self:sendReq("active.pjjl.rankreward",{rank=rank},callback)
end

-- 配件精炼 记录
function socketHelper:pjjl_report(callback)
    self:sendReq("active.pjjl.report",{},callback)
end

-- 福运满满 刷新接口
function socketHelper:fymm_refresh(callback)
    self:sendReq("active.fymm.refresh",{},callback)
end

-- 福运满满 直购测试接口
function socketHelper:fymm_testCharge(product_name, callback)
    self:sendReq("active.fymm.testCharge",{product_name=product_name},callback)
end

-- 福运满满 领奖接口
function socketHelper:fymm_getChargeReward(giftId, callback)
    self:sendReq("active.fymm.reward",{id=giftId},callback)
end

-- 年中促销 刷新
function socketHelper:nzcx_refresh(callback)
    self:sendReq("active.nzcx.refresh",{},callback)
end

-- 年中促销 商店兑换
function socketHelper:nzcx_buy(callback,id)
    self:sendReq("active.nzcx.buy",{id=id},callback)
end

-- 年中促销 礼包领奖
function socketHelper:nzcx_reward(callback,step,id,choicdId)
    self:sendReq("active.nzcx.reward",{step=step,id=id,choicdId=choicdId},callback)
end

-- 年中促销 测试
function socketHelper:nzcx_testCharge(product_name,callback)
    self:sendReq("active.nzcx.testCharge",{product_name=product_name},callback)
end

-- 将领学院 刷新
function socketHelper:jlxy_refresh(callback)
    self:sendReq("hero.jlxy.refresh",{},callback)
end

-- 将领学院 抽奖
function socketHelper:jlxy_lottery(num,callback)
    self:sendReq("hero.jlxy.lottery",{num=num},callback)
end

-- 将领学院 商店兑换
function socketHelper:jlxy_exchange(idx,num,callback)
    self:sendReq("hero.jlxy.exchange",{idx=idx,num=num},callback)
end

-- 将领学院 宝箱奖励
function socketHelper:jlxy_boxReward(choiceReward,callback)
    self:sendReq("hero.jlxy.boxReward",{choiceReward=choiceReward},callback)
end

-- 将领学院 抽奖记录
-- function socketHelper:jlxy_report(callback)
--     self:sendReq("active.jlxy.report",{},callback)
-- end

-- 祈愿活动 刷新
function socketHelper:qyhd_refresh(callback)
    self:sendReq("active.qyhd.refresh",{},callback)
end
-- 祈愿活动 保存
function socketHelper:qyhd_choose(callback,choose)
    self:sendReq("active.qyhd.chooseRewards",{choose=choose},callback)
end
-- 祈愿活动 抽奖
function socketHelper:qyhd_choujiang(callback,num)
    self:sendReq("active.qyhd.lottery",{num=num},callback)
end
-- 祈愿活动 抽奖记录
function socketHelper:qyhd_report(callback)
    self:sendReq("active.qyhd.report",{},callback)
end

-- 石油勘探 刷新
function socketHelper:sykt_refresh(callback)
    self:sendReq("active.sykt.refresh",{},callback)
end

-- 石油勘探 抽奖记录
function socketHelper:sykt_report(callback)
    self:sendReq("active.sykt.report",{},callback)
end

-- 石油勘探 勘探
function socketHelper:sykt_explore(callback)
    self:sendReq("active.sykt.explore",{},callback)
end

-- 石油勘探 开采
function socketHelper:sykt_exploit(idx,callback)
    self:sendReq("active.sykt.exploit",{idx=idx},callback)
end

-- 石油勘探 加速
function socketHelper:sykt_accelerate(idx,callback)
    self:sendReq("active.sykt.accelerate",{idx=idx},callback)
end

-- 石油勘探 领奖
function socketHelper:sykt_reward(idx,callback)
    self:sendReq("active.sykt.reward",{idx=idx},callback)
end

-- 极致培养 刷新
function socketHelper:jzpy_refresh(callback)
    self:sendReq("active.jzpy.refresh",{},callback)
end

-- 极致培养 选择方案
function socketHelper:jzpy_choose(id,callback)
    self:sendReq("active.jzpy.choose",{id=id},callback)
end

-- 极致培养 购买
function socketHelper:jzpy_buy(gid,callback)
    self:sendReq("active.jzpy.buy",{gid=gid},callback)
end

-- 极致培养 领取
function socketHelper:jzpy_reward(gid,callback)
    self:sendReq("active.jzpy.reward",{gid=gid},callback)
end

-- 极致培养 直购测试
function socketHelper:jzpy_testPay(pro,callback)
    self:sendReq("pay.testpay",{product_name=pro},callback)
end

-- 军事展览馆 刷新
function socketHelper:jszlg_refresh(callback)
    self:sendReq("active.jszlg.refresh",{},callback)
end

-- 军事展览馆 组装武器
function socketHelper:jszlg_useItem(useNumTb, callback)
    self:sendReq("active.jszlg.assemble",useNumTb,callback)
end

-- 军事展览馆 组装记录
function socketHelper:jszlg_getRecord(callback)
    self:sendReq("active.jszlg.assemblelog",{},callback)
end

-- 军事展览馆 每日委托任务领奖
function socketHelper:jszlg_getDailyReward(callback)
    self:sendReq("active.jszlg.dailyreward",{},callback)
end

-- 军事展览馆 成就任务领奖
function socketHelper:jszlg_getAchReward(tType, tIndex, callback)
    self:sendReq("active.jszlg.reward",{q=tType, idx=tIndex},callback)
end

-- 军事展览馆 图鉴需要展示的组装记录
function socketHelper:jszlg_getWeaponMakeRecord(callback)
    self:sendReq("active.jszlg.get",{},callback)
end

-- 补给科技进化 刷新
function socketHelper:bjkjjh_refresh(callback)
    self:sendReq("active.kjjh.refresh",{},callback)
end

-- 补给科技进化 领充值奖励
function socketHelper:bjkjjh_getChargeReward(callback, idx)
    self:sendReq("active.kjjh.zgreward",{idx=idx},callback)
end

-- 补给科技进化 领任务奖励
function socketHelper:bjkjjh_getTaskReward(callback, tid, tType)
    self:sendReq("active.kjjh.reward",{type=tType, idx=tid},callback)
end

-- 补给科技进化 购买道具
function socketHelper:bjkjjh_shop(itemId, num, callback)
    self:sendReq("active.kjjh.shop",{idx=itemId, num=num},callback)
end

-- 补给科技进化 直购测试
function socketHelper:bjkjjh_testCharge(product_name, callback)
    self:sendReq("pay.testpay",{product_name=product_name},callback)
end

-- 杂货铺活动 刷新
function socketHelper:zhp_refresh(callback)
    self:sendReq("active.zhp.refresh",{},callback)
end

-- 杂货铺活动 领取贝壳奖励
function socketHelper:zhp_getCoin(callback)
    self:sendReq("active.zhp.cleanbk", {}, callback)
end

-- 杂货铺活动 代币log
function socketHelper:zhp_log(callback)
    self:sendReq("active.zhp.getbk",{},callback)
end

-- 杂货铺活动 根据分享码获取某个玩家的杂货铺数据
function socketHelper:zhp_shopInfo(shareCode, callback)
    self:sendReq("active.zhp.getzhp",{code=shareCode},callback)
end

-- 杂货铺活动 刷新自己的商店 gem -- 刷新需要的钻石数量
function socketHelper:zhp_refreshShop(gem, callback)
    self:sendReq("active.zhp.refshop",{gem=gem},callback)
end

-- 杂货铺活动 出售零件
function socketHelper:zhp_sellProp(num, price, code, callback)
    self:sendReq("active.zhp.sell",{num=num, price=price, code=code},callback)
end

-- 杂货铺活动 领任务奖励
function socketHelper:zhp_task(tIndex, callback)
    self:sendReq("active.zhp.trwd",{idx=tIndex},callback)
end

-- 杂货铺活动 代币兑换
function socketHelper:zhp_exchange(code, num, idx, callback)
    self:sendReq("active.zhp.exchange",{code=code, num=num, idx=idx},callback)
end

-- 花花僵尸 排行榜
function socketHelper:hhjs_rankList(callback,rid)
    self:sendReq("active.hhjs.ranklist",{rid=rid},callback)
end

-- 花花僵尸 任务领奖
function socketHelper:hhjs_taskReward(callback,id1,id2)
    self:sendReq("active.hhjs.reward",{id1=id1,id2=id2},callback)
end

-- 花花僵尸 给后端发送游戏数据
function socketHelper:hhjs_randOver(callback,task,isover)
    self:sendReq("active.hhjs.randover",{task=task,isover=isover},callback)
end

-- 组装飞艇活动 刷新
function socketHelper:zzft_refresh(callback)
    self:sendReq("active.zzft.get",{},callback)
end

-- 组装飞艇活动 选择飞艇
function socketHelper:zzft_selectType(aType, callback)
    self:sendReq("active.zzft.selt",{aid=aType},callback)
end

-- 组装飞艇活动 领区块奖励
function socketHelper:zzft_getAReward(areaID, callback)
    self:sendReq("active.zzft.receive",{area=areaID},callback)
end

-- 组装飞艇活动 领任务奖励
function socketHelper:zzft_getTaskReward(callback, tid, tType)
    self:sendReq("active.zzft.task",{tid=tType, d=tid},callback)
end

-- 组装飞艇活动 购买道具
function socketHelper:zzft_shop(itemId, num, callback)
    self:sendReq("active.zzft.buy",{sid=itemId, num=num},callback)
end

-- 放置拼图
function socketHelper:zzft_lightPic(callback, useNum)
    self:sendReq("active.zzft.assemble",{num=useNum},callback)
end

-- 修复将领技能数据丢失
function socketHelper:heroSkillRepair(callback)
    self:sendReq("hero.repair",{},callback)
end

-- 军旅宿舍 获取模块信息
function socketHelper:dormitory_get(callback)
    self:sendReq("dormitory.dormitory.get",{},callback)
end

-- 军旅宿舍 管理室升级
function socketHelper:dormitory_lvUp(callback)
    self:sendReq("dormitory.dormitory.levelup",{},callback)
end
-- 军旅宿舍 管理室升级奖励
function socketHelper:dormitory_reward(idx,callback)
    self:sendReq("dormitory.dormitory.reward",{idx=idx},callback)
end

-- 军旅宿舍 家具装配
function socketHelper:dormitory_assemble(rid,fid,idx,callback)
    self:sendReq("dormitory.room.assemble",{rid=rid,fid=fid,idx=idx},callback)
end

-- 军旅宿舍 一键装配
function socketHelper:dormitory_assembleAll(callback)
    self:sendReq("dormitory.room.assembleAll",{},callback)
end

-- 军旅宿舍 家具卸下
function socketHelper:dormitory_remove(rid,idx,callback)
    self:sendReq("dormitory.room.remove",{rid=rid,idx=idx},callback)
end
-- 军旅宿舍 升级房间
function socketHelper:dormitory_lvup(rid,callback)
    self:sendReq("dormitory.room.levelup",{rid=rid},callback)
end

-- 军旅宿舍 房间解锁
function socketHelper:dormitory_unlock(rid,callback)
    self:sendReq("dormitory.room.startUnlocking",{rid=rid},callback)
end

-- 军旅宿舍 访客列表
function socketHelper:dormitory_visitList(callback)
    self:sendReq("dormitory.visit.memlist",{},callback)
end

-- 军旅宿舍 打扫记录
function socketHelper:dormitory_sweepLog(callback)
    self:sendReq("dormitory.visit.visitedlog",{},callback)
end
-- 军旅宿舍 获取房间信息
function socketHelper:dormitory_getroominfo(uid,callback)
    self:sendReq("dormitory.visit.getroominfo",{uid=uid},callback)
end
-- 军旅宿舍 打扫
function socketHelper:dormitory_sweep(uid,callback)
    self:sendReq("dormitory.visit.cleanup",{uid=uid},callback)
end

-- 军旅宿舍 家具突破
function socketHelper:dormitory_break(fid,fids,pnum,callback)
    self:sendReq("dormitory.furniture.break",{fid=fid,fids=fids,pnum=pnum},callback)
end

-- 军旅宿舍 家具分解
function socketHelper:dormitory_resolve(fid,quality,callback)
    self:sendReq("dormitory.furniture.resolve",{fid=fid,quality=quality},callback)
end

-- 军旅宿舍 派遣选船
function socketHelper:dormitory_choose(kid,idx,callback)
    self:sendReq("dormitory.send.choose",{kid=kid,idx=idx},callback)
end

-- 军旅宿舍 派遣
function socketHelper:dormitory_dispatch(kid,idx,callback)
    self:sendReq("dormitory.send.send",{kid=kid,idx=idx},callback)
end

-- 军旅宿舍 派遣奖励
function socketHelper:dormitory_pqReward(kid,callback,isall)
    self:sendReq("dormitory.send.reward",{kid=kid,isall=isall},callback)
end

-- 军旅宿舍 派遣加速
function socketHelper:dormitory_pqSpdUp(kid,callback)
    self:sendReq("dormitory.send.speedup",{kid=kid},callback)
end

-- 军旅宿舍 派遣取消
function socketHelper:dormitory_pqCancel(kid,callback)
    self:sendReq("dormitory.send.cancel",{kid=kid},callback)
end
-- 军旅宿舍 属性综合
function socketHelper:dormitory_getAllAttr(callback)
    self:sendReq("dormitory.dormitory.getAttrInfo",{},callback)
end
-- 军旅宿舍 碎片合成
function socketHelper:dormitory_compound(fid,callback)
    self:sendReq("dormitory.furniture.compound",{ffid=fid},callback)
end
-- 军旅宿舍 碎片分解
function socketHelper:dormitory_fresolve(fid,num,callback)
    self:sendReq("dormitory.furniture.fresolve",{ffid=fid,num=num},callback)
end
-- 军旅宿舍 回收宝箱领取
function socketHelper:dormitory_dispatchBoxGet(callback,num)
    self:sendReq("dormitory.send.exchange",{num=num},callback)
end
-- 军旅宿舍 回收宝箱打开
function socketHelper:dormitory_dispatchBoxOpen(callback,id,num)
    self:sendReq("dormitory.send.openbox",{id=id,num=num},callback)
end

-- 世界杯商店 购买
function socketHelper:activeShop2_shop(tab,idx,num,callback)
    self:sendReq("active.activeshop2.shop",{tab=tab,idx=idx,num=num},callback)
end

-- 世界杯商店 商店刷新
function socketHelper:activeShop2_refresh(callback)
    self:sendReq("active.activeshop2.refresh",{},callback)
end

-- 荣耀密令_刷新
function socketHelper:sjbzl_refresh(callback)
    self:sendReq("active.sjbzl.refresh",{},callback)
end

-- 荣耀密令_获奖记录
function socketHelper:sjbzl_getReportLog(callback)
    self:sendReq("active.sjbzl.getReportLog",{},callback)
end

-- 荣耀密令_购买积分
function socketHelper:sjbzl_buy(id,num,callback)
    self:sendReq("active.sjbzl.buy",{id=id,num=num},callback)
end
-- 荣耀密令 一键领取
function socketHelper:sjbzl_get(callback)
    self:sendReq("active.sjbzl.get",{},callback)
end
-- 荣耀密令 领取荣耀奖励
function socketHelper:sjbzl_big(i, callback)
    self:sendReq("active.sjbzl.big",{i=i},callback)
end

--世界杯签到 刷新
function socketHelper:sjbqd_refresh(callback)
    self:sendReq("active.sjbqd.refresh",{},callback)
end
--世界杯签到 签到
function socketHelper:sjbqd_sign(callback)
    self:sendReq("active.sjbqd.sign",{},callback)
end
--世界杯签到 补签
function socketHelper:sjbqd_recheck(callback)
    self:sendReq("active.sjbqd.recheck",{},callback)
end

--球赛竞猜 刷新
function socketHelper:qsjc_refresh(callback)
    self:sendReq("active.qsjc.pool",{},callback)
end
--球赛竞猜 赛程
function socketHelper:qsjc_getSc(callback)
    self:sendReq("active.qsjc.getSchedule",{},callback)
end
--球赛竞猜 下注
function socketHelper:qsjc_guess(day,game,result,prop,callback)
    self:sendReq("active.qsjc.guess",{day=day,group=game,result=result,prop=prop},callback)
end

-- 联合对抗活动 刷新  zlist（服务器列表）
function socketHelper:lhdk_refresh(callback, zlist)
    self:sendReq("active.lhdk.refresh",{zlist=zlist},callback)
    -- self:sendReq("active.lhdk.refresh",{},callback)
end

-- 联合对抗活动 射门
function socketHelper:lhdk_shoot(callback)
    self:sendReq("active.lhdk.shoot",{},callback)
end

-- 联合对抗活动 助力
function socketHelper:lhdk_help(callback, uid)
    self:sendReq("active.lhdk.help",{uid=uid},callback)
end

-- 联合对抗活动 领任务奖励
function socketHelper:lhdk_task(callback, taskType, tid)
    self:sendReq("active.lhdk.taskreward",{type=taskType, idx=tid},callback)
end

-- 活动 远海侦查 刷新
function socketHelper:yhzc_refresh(callback)
    self:sendReq("active.yhzc.refresh",{},callback)
end

-- 活动 远海侦查 礼包领奖
function socketHelper:yhzc_gift(idx, callback)
    self:sendReq("active.yhzc.reward",{idx=idx},callback)
end

-- 活动 远海侦查 任务领奖
function socketHelper:yhzc_task(idx, callback)
    self:sendReq("active.yhzc.taskreward",{idx=idx},callback)
end

-- 家具设计师 刷新
function socketHelper:jjsjs_refresh(callback)
    self:sendReq("active.jjsjs.refresh",{},callback)
end

-- 家具设计师 领取任务奖励
function socketHelper:jjsjs_task(callback)
    self:sendReq("active.jjsjs.task",{},callback)
end

-- 家具设计师 抽奖
function socketHelper:jjsjs_lottery(num,callback)
    self:sendReq("active.jjsjs.lottery",{num=num},callback)
end

-- 家具设计师 解锁特权
function socketHelper:jjsjs_unlock(rid,callback)
    self:sendReq("active.jjsjs.activation",{rid=rid},callback)
end
-- 家具设计师 抽奖记录
function socketHelper:jjsjs_report(callback)
    self:sendReq("active.jjsjs.getlog",{},callback)
end
-- 家具设计师 选择
function socketHelper:jjsjs_select(num,callback)
    self:sendReq("active.jjsjs.choose",{co=num},callback)
end

-- 收集海星2 刷新
function socketHelper:sjhx2_refresh(callback)
    self:sendReq("active.sjhx2.refresh",{},callback)
end

-- 收集海星2 抽取buff
function socketHelper:sjhx2_lottery(bid,callback)
    self:sendReq("active.sjhx2.lottery",{bid=bid},callback)
end
-- 收集海星2 激活buff
function socketHelper:sjhx2_active(callback)
    self:sendReq("active.sjhx2.active",{},callback)
end
-- 收集海星2 任务奖励
function socketHelper:sjhx2_task(tid,callback)
    self:sendReq("active.sjhx2.task",{tid=tid},callback)
end

-- 回收特遣队活动 刷新
function socketHelper:hstqd_refresh(callback)
    self:sendReq("active.hstqd.refresh",{},callback)
end

-- 回收特遣队活动 扔骰子
function socketHelper:hstqd_random(callback)
    self:sendReq("active.hstqd.lottery",{},callback)
end

-- 回收特遣队活动 选节点奖励
function socketHelper:hstqd_choose(rIndex, callback)
    self:sendReq("active.hstqd.choose",{idx=rIndex},callback)
end

-- 回收特遣队活动 领循环任务奖励
function socketHelper:hstqd_task(callback)
    self:sendReq("active.hstqd.reward",{idx=1},callback)
end

-- 回收特遣队活动 激活特权
function socketHelper:hstqd_unlock(priIndex, callback)
    self:sendReq("active.hstqd.activate",{idx=priIndex},callback)
end

-- 装扮宝库 刷新
function socketHelper:zbbk_refresh(callback)
    self:sendReq("active.zbbk.refresh",{num=num},callback)
end

-- 装扮宝库 宝库列表
function socketHelper:zbbk_poolList(callback)
    self:sendReq("active.zbbk.list",{},callback)
end

-- 装扮宝库 主题宝库抽奖
function socketHelper:zbbk_draw(drawNum, callback)
    self:sendReq("active.zbbk.lottery",{num=drawNum},callback)
end

-- 装扮宝库 触发宝库抽奖 poolId 宝库id
function socketHelper:zbbk_drawOther(poolId, drawNum, callback)
    self:sendReq("active.zbbk.relottery",{id=poolId, num=drawNum},callback)
end

-- 装扮宝库 抽奖记录
function socketHelper:zbbk_drawRecord(callback)
    self:sendReq("active.zbbk.report",{},callback)
end

-- 装扮宝库 购买抽奖道具
function socketHelper:zbbk_buyProp(num, callback)
    self:sendReq("active.zbbk.buy",{num=num},callback)
end

-- 装扮宝库 领任务奖励
function socketHelper:zbbk_task(callback)
    self:sendReq("active.zbbk.taskreward",{},callback)
end

-- 装扮宝库 领取兑奖券 id 宝库id
function socketHelper:zbbk_getShopItem(id, callback)
    self:sendReq("active.zbbk.propreward",{id=id},callback)
end

-- 装扮宝库 商店购买
function socketHelper:zbbk_shop(num, shopId, shopIndex, callback, useCoin)
    self:sendReq("active.zbbk.shop",{num=num, shopID=shopId, idx=shopIndex, useCoin=useCoin},callback)
end

-- 吉运扭蛋活动 刷新
function socketHelper:jynd_refresh(callback)
    self:sendReq("active.jynd.refresh",{},callback)
end

-- 吉运扭蛋活动 抽奖
function socketHelper:jynd_draw(callback)
    self:sendReq("active.jynd.lottery",{},callback)
end

-- 吉运扭蛋活动 选奖励
function socketHelper:jynd_selectR(paramTb, callback)
    self:sendReq("active.jynd.choose",paramTb,callback)
end

-- 吉运扭蛋活动 测试借口
function socketHelper:jynd_addVP(vp, callback)
    self:sendReq("active.jynd.testCharge", {vippoint=vp},callback)    
end

-- 雪人大战 刷新
function socketHelper:xrdz_refresh(callback)
    self:sendReq("active.xrdz.refresh",{},callback) 
end
-- 雪人大战 匹配
function socketHelper:xrdz_apply(callback)
    self:sendReq("active.xrdz.apply",{},callback) 
end
-- 雪人大战 取消匹配
function socketHelper:xrdz_cancel(callback)
    self:sendReq("active.xrdz.cancel",{},callback) 
end
--雪人大战 设置阵容
function socketHelper:xrdz_setinfo(info,callback)
    self:sendReq("active.xrdz.setinfo",{info=info},callback) 
end
--雪人大战 掷骰子
function socketHelper:xrdz_lottery(step,callback)
    self:sendReq("active.xrdz.lottery",{step=step},callback) 
end
--雪人大战 对战刷新
function socketHelper:xrdz_query(callback)
    self:sendReq("active.xrdz.query",{},callback) 
end
--雪人大战 结束本局
function socketHelper:xrdz_over(callback)
    self:sendReq("active.xrdz.over",{},callback) 
end
--雪人大战 排行榜
function socketHelper:xrdz_rank(callback)
    self:sendReq("active.xrdz.ranklist",{},callback) 
end
--雪人大战 兑换礼盒
function socketHelper:xrdz_exchange(callback)
    self:sendReq("active.xrdz.exchange",{},callback)  
end
--雪人大战 对战记录
function socketHelper:xrdz_record(callback)
    self:sendReq("active.xrdz.report",{},callback)  
end
--雪人大战 进度生效
function socketHelper:xrdz_setJd(callback)
    self:sendReq("active.xrdz.change",{},callback)  
end

-- 海域争霸 初始化
function socketHelper:serverSeaWarTeamInit(callback)
    self:sendReq("seawarteam.opt.refresh",{},callback)
end

-- 海域争霸 获取设置部队信息
function socketHelper:serverSeaWarTeamGetTroop(callback)
    self:sendReq("seawarteam.opt.get",{},callback)
end

-- 海域争霸 设置进攻部队
function socketHelper:serverSeaWarTeamSetTroop1(callback,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_ServerSea1)
    self:sendReq("seawarteam.opt.setattack",tb,callback)
end

-- 海域争霸 设置防守部队
function socketHelper:serverSeaWarTeamSetTroop2(callback,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_ServerSea2)
    self:sendReq("seawarteam.opt.setdeftroops",tb,callback)
end

-- 海域争霸 设置防守后备池
function socketHelper:serverSeaWarTeamSetTroop3(callback,fleetinfo)
    self:sendReq("seawarteam.opt.setreserve",{fleetinfo=fleetinfo},callback)
end

-- 海域争霸 设置防守人员
function socketHelper:serverSeaWarTeamSetDefender(callback,bid,mid,rg)
    self:sendReq("seawarteam.opt.setdefender",{bid=bid,mid=mid,rg=rg},callback)
end

-- 海域争霸 钻石恢复部队
function socketHelper:serverSeaWarTeamResume(callback)
    self:sendReq("seawarteam.opt.recovery",{},callback)
end

-- 海域争霸 选择技能
-- opt: 1=装备技能 0=卸载技能 2=使用技能 
function socketHelper:serverSeaWarTeamSkill(callback,sid,opt,build,line)
    self:sendReq("seawarteam.opt.choicesk",{sid=sid,opt=opt,buildid=build,line=line},callback)
end

-- 海域争霸 选择路线
function socketHelper:serverSeaWarSetLine(callback,line)
    self:sendReq("seawarteam.opt.seleline",{line=line},callback)
end

-- 海域争霸 进入地图初始化
function socketHelper:serverSeaWarMapInit(callback,line,build,d)
    self:sendReq("seawarteam.opt.getmapview",{line=line,build=build,d=d},callback)
end

-- 海域争霸 自动设置防守成员
function socketHelper:serverSeaWarMapAuto(callback,line)
    self:sendReq("seawarteam.opt.autosetdef",{line=line},callback)
end

-- 海域争霸 查看指定建筑成员信息
function socketHelper:serverSeaWarMapGetUserInfo(callback,build)
    self:sendReq("seawarteam.opt.getuinfo",{build=build},callback)
end

-- 海域争霸 获取本军团的成员列表
function socketHelper:serverSeaWarMapMemberList(callback)
    self:sendReq("seawarteam.opt.memberlist",{},callback)
end

-- 海域争霸 对阵、任务初始化
function socketHelper:serverSeaWarTaskInit(callback)
    self:sendReq("seawarteam.opt.getrelist",{},callback)
end

-- 海域争霸 领取任务奖励
function socketHelper:serverSeaWarTaskReward(callback,tid,idx)
    self:sendReq("seawarteam.opt.task",{tid=tid,idx=idx},callback)
end

-- 海域争霸 商店兑换
function socketHelper:serverSeaWarShopBuy(callback,i,n)
    self:sendReq("seawarteam.opt.exchange",{i=i,n=n},callback)
end

-- 海域争霸 排行榜初始化
function socketHelper:serverSeaWarRankList(callback)
    self:sendReq("seawarteam.opt.ranklist",{},callback)
end

-- 海域争霸 当前我方所有buff
function socketHelper:serverSeaWarBuffList(callback)
    self:sendReq("seawarteam.opt.getskill",{},callback)
end

-- 海域争霸 攻击
function socketHelper:serverSeaWarAttack(callback,bid)
    self:sendReq("seawarteam.opt.attack",{bid=bid},callback)
end

-- 海域争霸 路线人数
function socketHelper:serverSeaWarRoadInfo(callback)
    self:sendReq("seawarteam.opt.roadInfo",{},callback)
end

-- 海域争霸 请求技能列表
function socketHelper:serverSeaWarGetSkill(callback)
    self:sendReq("seawarteam.opt.getskill",{},callback)
end

-- 新年礼盒 刷新
function socketHelper:xnlh_refresh(callback)
    self:sendReq("active.xnlh.refresh",{},callback)
end

-- 新年礼盒 购买礼盒
function socketHelper:xnlh_buy(boxid,reward,join,groupid,callback)
    self:sendReq("active.xnlh.buy",{idx=boxid,choose=reward,join=join,groupid=groupid},callback)
end

-- 新年礼盒 加入队伍
function socketHelper:xnlh_join(groupid,callback)
    self:sendReq("active.xnlh.join",{groupid=groupid},callback)
end

-- 新年礼盒 礼盒领奖
function socketHelper:xnlh_giftreward(groupid,num,callback)
    self:sendReq("active.xnlh.giftreward",{sid=groupid,numidx=num},callback)
end

-- 新年礼盒 礼盒集市
function socketHelper:xnlh_list(callback,flag)
    self:sendReq("active.xnlh.list",{flag=flag},callback)
end
-- 新年礼盒 领取直购礼盒
function socketHelper:xnlh_reward(sid,callback)
    self:sendReq("active.xnlh.reward",{sid=sid},callback)
end

-- 俄罗斯轮盘赌活动 刷新
function socketHelper:elslpd_refresh(callback)
    self:sendReq("active.elslpd.refresh",{},callback)
end

-- 俄罗斯轮盘赌活动 进度领奖
function socketHelper:elslpd_getDrawReward(rKey,callback)
    self:sendReq("active.elslpd.getDrawReward",{rKey=rKey},callback)
end

-- 俄罗斯轮盘赌活动 抽奖
function socketHelper:elslpd_draw(isTen, callback) -- isTen 是否是十连 0 是单次 1是十连
    self:sendReq("active.elslpd.draw",{isTen = isTen},callback)
end

-- 俄罗斯轮盘赌活动 选择奖励
function socketHelper:elslpd_choose(choose,callback)
    self:sendReq("active.elslpd.choose",{choose=choose},callback)
end

-- 日常任务第三版 刷新
function socketHelper:dailyTask4_refresh(callback)
    self:sendReq("dailytask.reward.refresh4",{},callback)
end

-- 日常任务第三版 领奖
function socketHelper:dailyTask4_pointReward(callback,tid,tids)
    -- self:sendReq("dailytask.reward.point4",{tid=tid},callback)
    self:sendReq("dailytask.reward.allpoint",{tids=tids},callback)
end

-- 配件精炼 排行榜
function socketHelper:zbjlds_rankList(callback)
    self:sendReq("active.zbjlds.ranklist",{},callback)
end

-- 配件精炼 领取进度奖励
function socketHelper:zbjlds_numReward(callback,id)
    self:sendReq("active.zbjlds.numreward",{id=id},callback)
end

-- 配件精炼 领取排行奖励
function socketHelper:zbjlds_rankReward(callback,rank)
    self:sendReq("active.zbjlds.rankreward",{rank=rank},callback)
end

-- 配件精炼 记录
function socketHelper:zbjlds_report(callback)
    self:sendReq("active.zbjlds.report",{},callback)
end

-- 携友共进 初始化
function socketHelper:xygj_init(callback)
    self:sendReq("active.xygj.get",{},callback)  
end

-- 携友共进 选择奖励
function socketHelper:xygj_selectRwd(callback,index)
    self:sendReq("active.xygj.select",{index=index},callback)  
end

-- 携友共进 进入队伍
-- join: 1=成为队长 2=成为队员
function socketHelper:xygj_teamJoin(callback,join,code)
    self:sendReq("active.xygj.join",{join=join,code=code},callback)  
end

-- 携友共进 退出队伍
function socketHelper:xygj_teamQuit(callback)
    self:sendReq("active.xygj.quit",{},callback)  
end

-- 携友共进 选择牌
function socketHelper:xygj_selectCard(callback,card)
    self:sendReq("active.xygj.card",{card=card},callback)  
end

-- 携友共进 抽奖记录
function socketHelper:xygj_rewardLog(callback)
    self:sendReq("active.xygj.getlog",{},callback)  
end

-- 携友共进 抽奖记录
function socketHelper:xygj_dailyGiftBuy(callback,num)
    self:sendReq("active.xygj.buy",{num=num},callback)  
end

-- 活动 汤圆抽奖 初始化
function socketHelper:acTycj_get(callback)
    self:sendReq("active.tycj.get",{},callback)
end

-- 活动 汤圆抽奖 选择可选奖励
function socketHelper:acTycj_choose(callback,choose)
    self:sendReq("active.tycj.choose",{choose=choose},callback)
end

-- 活动 汤圆抽奖 抽奖
function socketHelper:acTycj_lottery(callback,lType,cost)
    self:sendReq("active.tycj.lottery",{type=lType,cost=cost},callback)
end

-- 活动 汤圆抽奖 任务领奖
function socketHelper:acTycj_taskReward(callback,idx,num)
    self:sendReq("active.tycj.reward",{idx=idx,num=num},callback)
end

-- 活动 汤圆抽奖 商店购买
function socketHelper:acTycj_shopBuy(callback,idx,num,cost,use)
    self:sendReq("active.tycj.shop",{idx=idx,num=num,cost=cost,use=use},callback)
end

-- 军装制作技术 刷新数据
function socketHelper:auProduct_init(callback)
    self:sendReq("armyuniform.tech.get",{},callback)
end

-- 军装制作技术 升级
function socketHelper:auProduct_up(callback)
    self:sendReq("armyuniform.tech.levelup",{},callback)
end

function socketHelper:auProduct_up2(callback)
    self:sendReq("armyuniform.tech.levelup2",{},callback)
end

-- 军装制作技术 升级加速
function socketHelper:auProduct_speedup(t, callback)
    self:sendReq("armyuniform.tech.speedup",{type=t},callback)
end

-- 军装制作技术 取消升级
function socketHelper:auProduct_cancel(callback)
    self:sendReq("armyuniform.tech.cancel",{},callback)
end

-- 数字融合 刷新
function socketHelper:szrh_get(callback)
    self:sendReq("active.szrh.get",{},callback)  
end

-- 数字融合 购买
function socketHelper:szrh_buy(num,callback)
    self:sendReq("active.szrh.buy",{num=num},callback)  
end

-- 数字融合 抽奖记录
function socketHelper:szrh_getlog(callback)
    self:sendReq("active.szrh.getlog",{},callback)  
end

-- 数字融合 排行榜
function socketHelper:szrh_getrank(callback)
    self:sendReq("active.szrh.getrank",{},callback)  
end

-- 数字融合 抽奖
function socketHelper:szrh_lottery(num,act,callback)
    self:sendReq("active.szrh.lottery",{num=num,act=act},callback)  
end

-- 数字融合 领取进度奖励
function socketHelper:szrh_receive(callback)
    self:sendReq("active.szrh.receive",{},callback)  
end

-- 数字融合 领取排行奖励
function socketHelper:szrh_recerank(callback)
    self:sendReq("active.szrh.recerank",{},callback)  
end

-- 神秘档案 初始化
function socketHelper:acSmda_init(callback,aname)
    self:sendReq("active.smda.get",{aname=aname},callback)
end

-- 神秘档案 领奖
function socketHelper:acSmda_reward(callback,aname,rid)
    self:sendReq("active.smda.receive",{aname=aname,rid=rid},callback)
end

-- 军团总动员 初始化
function socketHelper:acJtzdy_init(callback)
    self:sendReq("active.jtzdy.get",{},callback)
end

-- 军团总动员 接受任务
function socketHelper:acJtzdy_accept(callback,idx)
    self:sendReq("active.jtzdy.accept",{idx=idx},callback)
end

-- 军团总动员 放弃任务
function socketHelper:acJtzdy_cancel(callback,idx)
    self:sendReq("active.jtzdy.cancel",{idx=idx},callback)
end

-- 军团总动员 领取任务
function socketHelper:acJtzdy_reward(callback,idx)
    self:sendReq("active.jtzdy.reward",{idx=idx},callback)
end

-- 军团总动员 购买任务次数
function socketHelper:acJtzdy_buyTaskTimes(callback,cost)
    self:sendReq("active.jtzdy.buy",{cost=cost},callback)
end

-- 军团总动员 购买任务次数
function socketHelper:acJtzdy_rankList(callback)
    self:sendReq("active.jtzdy.ranklist",{},callback)
end

-- 军团总动员 购买任务次数
function socketHelper:acJtzdy_rewardLv(callback,idx,rtype)
    self:sendReq("active.jtzdy.rewardLv",{idx=idx,rtype=rtype},callback)
end

--战争传记刷新
function socketHelper:warTaleRefresh(callback)
    self:sendReq("memoir.memoir.get",{},callback)
end

--战争传记抽奖
function socketHelper:warTaleLottery(num,callback)
    self:sendReq("memoir.lottery.start",{num=num},callback)
end

--战争传记商店购买 key对应后端传来商店列表的key，id对应配置里商品的key， i..key
function socketHelper:warTaleShopBuy(shop,id,key,callback)
    self:sendReq("memoir.memoir.buy",{shop=shop,id=id,key=key},callback)
end

--战争传记刷新商店
function socketHelper:warTaleRefreshShop(callback)
    self:sendReq("memoir.memoir.refshop",{},callback)
end

--战争传记升级技能
function socketHelper:warTaleUpgradeSkill(sid,callback)
    self:sendReq("memoir.memoir.skill",{sid=sid},callback)
end

--战争传记扫荡
function socketHelper:warTaleRaid(callback)
    self:sendReq("memoir.stage.raid",{},callback)
end

--战争传记排行榜
function socketHelper:warTaleGetRank(callback)
    self:sendReq("memoir.memoir.getrank",{},callback)
end

--战争传记研究
function socketHelper:warTaleStu(callback)
    self:sendReq("memoir.study.start",{},callback)
end

--战争传记解锁树
function socketHelper:warTaleUnlock(tree,id,use,callback)
    self:sendReq("memoir.memoir.unlock",{tree=tree,id=id,use=use},callback)
end

--战争传记领取子传记奖励
function socketHelper:warTaleSbReward(tree,id,callback)
    self:sendReq("memoir.memoir.reward",{tree=tree,id=id},callback)
end

--战争传记设置心愿单
function socketHelper:warTaleSetXY(cid,callback)
    self:sendReq("memoir.lottery.setxy",{cid=cid},callback)
end

--战争传记刷新研究
function socketHelper:warTaleRefreshStu(callback)
    self:sendReq("memoir.study.refresh",{},callback)
end

--战争传记加速研究
function socketHelper:warTaleStuAcc(callback)
    self:sendReq("memoir.study.speedup",{},callback)
end

--战争传记记录
function socketHelper:warTaleLog(callback)
    self:sendReq("memoir.lottery.log",{},callback)
end

--战争传记获取训练营配置
function socketHelper:warTaleStageCfg(callback)
    self:sendReq("memoir.memoir.getstage",{},callback)
end

--战争传记领取周卡奖励
function socketHelper:warTaleGetZK(callback)
    self:sendReq("memoir.memoir.dayreward",{},callback)
end

--战争传记领取普通直购奖励
function socketHelper:warTaleGetGiftR(gIdx, callback)
    self:sendReq("memoir.memoir.zgreward",{idx=gIdx},callback)
end

-- 深海采集 刷新
function socketHelper:shcj_get(callback)
    self:sendReq("active.shcj.get",{},callback)  
end

-- 深海采集 抽奖
function socketHelper:shcj_lottery(type,num,callback)
    self:sendReq("active.shcj.lottery",{type=type,num=num},callback)  
end

-- 深海采集 抽奖记录
function socketHelper:shcj_report(callback)
    self:sendReq("active.shcj.report",{},callback)  
end

-- 深海采集 充值领奖
function socketHelper:shcj_reward(callback)
    self:sendReq("active.shcj.reward",{},callback)  
end

-- 深海采集 任务领奖
function socketHelper:shcj_taskReward(idx1,idx2,type,callback)
    self:sendReq("active.shcj.taskreward",{idx1=idx1,idx2=idx2,type=type},callback)  
end

-- 军旅兑换 初始化
function socketHelper:acJldh_init(callback)
    self:sendReq("active.jldh.get",{},callback)
end

-- 军旅兑换 兑换
function socketHelper:acJldh_exchange(callback,idx,num)
    self:sendReq("active.jldh.exchange",{idx=idx,num=num},callback)
end

-- 军旅兑换 兑换2
function socketHelper:acJldh_exchange2(callback,dormKey,aid)
    self:sendReq("active.jldh.change",{aid=aid,idx=dormKey},callback)
end

-- 幸运采购 刷新
function socketHelper:xycg_refresh(callback)
    self:sendReq("active.xycg.refresh",{},callback)  
end

-- 幸运采购 领充值奖励
function socketHelper:xycg_getChargeR(idx, callback)
    self:sendReq("active.xycg.receive",{idx=idx},callback)  
end

-- 幸运采购 商店兑换
function socketHelper:xycg_shop(shopID, num, callback)
    self:sendReq("active.xycg.shop",{sid=shopID, num=num},callback)  
end

-- 旋转指针 刷新
function socketHelper:xzzz_refresh(callback)
    self:sendReq("active.xzzz.refresh",{},callback)  
end

-- 旋转指针 选择奖励
function socketHelper:xzzz_choose(idx, ridx, callback)
    self:sendReq("active.xzzz.choose",{idx=idx, ridx=ridx},callback)  
end

-- 旋转指针 抽奖
function socketHelper:xzzz_lottery(num, callback)
    self:sendReq("active.xzzz.lottery",{num=num},callback)  
end

-- 旋转指针 购买道具
function socketHelper:xzzz_buy(num, callback)
    self:sendReq("active.xzzz.buy",{num=num},callback)  
end

-- 军团演习 刷新
function socketHelper:seaDrillWar_get(callback)
    self:sendReq("seadrillwar.seadrillwar.get",{},callback)
end

-- 军团演习 选择舰船
function socketHelper:seaDrillWar_chooseTroop(callback,idx)
    self:sendReq("seadrillwar.seadrillwar.choosetroop",{idx=idx},callback)
end

-- 军团演习 选择海区
function socketHelper:seaDrillWar_chooseArea(callback,id,troops,troopsnum)
    self:sendReq("seadrillwar.seadrillwar.choosearea",{id=id,troops=troops,troopsnum=troopsnum},callback)
end

-- 军团演习 随机战舰
function socketHelper:seaDrillWar_rand(callback)
    self:sendReq("seadrillwar.seadrillwar.rand",{},callback)
end

-- 军团演习 匹配对手
function socketHelper:seaDrillWar_match(callback,troops,troopsnum)
    self:sendReq("seadrillwar.seadrillwar.match",{troops=troops,troopsnum=troopsnum},callback)
end

-- 军团演习 对战
function socketHelper:seaDrillWar_battle(callback,didx,troops,troopsnum)
    self:sendReq("seadrillwar.seadrillwar.battle",{didx=didx,troops=troops,troopsnum=troopsnum},callback)
end

-- 军团演习 购买
function socketHelper:seaDrillWar_shop(callback,id,num)
    self:sendReq("seadrillwar.seadrillwar.shop",{id=id,num=num},callback)
end

-- 军团演习 直购领奖
function socketHelper:seaDrillWar_zgReward(callback,giftid)
    self:sendReq("seadrillwar.seadrillwar.zgreward",{giftid=giftid},callback)
end

-- 军团演习 获取排行
function socketHelper:seaDrillWar_rank(callback)
    self:sendReq("seadrillwar.seadrillwar.ranklist",{},callback)
end

-- 军团演习 升级海区
function socketHelper:seaDrillWar_levelUp(callback,areaid)
    self:sendReq("seadrillwar.seadrillwar.levelup",{areaid = areaid},callback)
end

-- 军团演习 选择事件
function socketHelper:seaDrillWar_chooseEvent(callback,eidx,idx,pidx,replace,troops,troopsnum)
    self:sendReq("seadrillwar.seadrillwar.chooseevent",{eidx=eidx,idx=idx,pidx=pidx,replace=replace,troops=troops,troopsnum=troopsnum},callback)
end

--军团演习 购买失败次数
function socketHelper:seaDrillWar_buy(callback,cost)
    self:sendReq("seadrillwar.seadrillwar.buy",{cost=cost},callback)
end

--军团演习 任务领奖
function socketHelper:seaDrillWar_taskReward(callback,tid)
    self:sendReq("seadrillwar.seadrillwar.taskreward",{tid=tid},callback)
end

--军团演习 获取战报
function socketHelper:seaDrillWar_report(callback)
    self:sendReq("seadrillwar.seadrillwar.report",{},callback)
end

-- 北美重新绑定账号 领奖
function socketHelper:rebindGetReward(callback)
    self:sendReq("user.rjoysward",{},callback)
end

-- 好礼连线
function socketHelper:hllx_refresh(callback)
    self:sendReq("active.hllx.refresh",{},callback)
end

-- 好礼连线领奖
function socketHelper:hllx_reward(params,callback)
    self:sendReq("active.hllx.reward",{type = params.type,idx = params.idx},callback)
end

--传记比拼 首页数据
function socketHelper:zjbp_refresh(callback)
    self:sendReq("active.zjbp.refresh",{},callback)
end

--传记比拼 排行列表
function socketHelper:zjbp_ranklist(callback)
    self:sendReq("active.zjbp.ranklist",{},callback)
end

--传记比拼 领取奖励
function socketHelper:zjbp_task(idx,callback)
    self:sendReq("active.zjbp.task",{idx = idx},callback)
end

-- 集结进攻 刷新
function socketHelper:jjjg_refresh(callback)
    self:sendReq("active.jjjg.refresh",{},callback)
end

-- 集结进攻 攻打
function socketHelper:jjjg_attack(attackNum, callback)
    self:sendReq("active.jjjg.attack",{num=attackNum},callback)
end

-- 集结进攻 获取伤害信息
function socketHelper:jjjg_damageIngo(callback)
    self:sendReq("active.jjjg.dmginfo",{},callback)
end

-- 集结进攻 幸运榜
function socketHelper:jjjg_luckyInfo(callback)
    self:sendReq("active.jjjg.luckyinfo",{},callback)
end

-- 集结进攻 排行榜
function socketHelper:jjjg_rank(callback)
    self:sendReq("active.jjjg.ranklist",{},callback)
end

-- 集结进攻 奖励记录
function socketHelper:jjjg_rewardLog(callback)
    self:sendReq("active.jjjg.report",{},callback)
end

-- 集结进攻 任务领奖
function socketHelper:jjjg_taskReward(callback, tType, idx)
    self:sendReq("active.jjjg.taskreward",{type=tType, idx=idx},callback)
end

-- 异能塔任务
function socketHelper:alienArms_taskReward(callback,tid)
    self:sendReq("alien.alienarms.task",{idx=tid},callback)
end

-- 异星战略选择奖励
function socketHelper:alienArms_chooseReward(callback,idx)
    self:sendReq("alien.alienarms.choose",{idx=idx},callback)
end

--飞艇演习首页
function socketHelper:ftyx_refresh(callback)
    self:sendReq("active.ftyx.refresh",{},callback)
end

--飞艇演习排行榜
function socketHelper:ftyx_ranklist(callback)
    self:sendReq("active.ftyx.ranklist",{},callback)
end

--飞艇演习领取进度奖励
function socketHelper:ftyx_extrareward(callback)
    self:sendReq("active.ftyx.extrareward",{},callback)
end

--飞艇演习抽奖 
function socketHelper:ftyx_lottery(num,callback)
    self:sendReq("active.ftyx.lottery",{num = num},callback)
end

--飞艇演习抽奖 记录
function socketHelper:ftyx_lotteryreport(callback)
    self:sendReq("active.ftyx.lotteryreport",{},callback)
end

--飞艇演习抽奖 幸运记录
function socketHelper:ftyx_luckyreport(callback)
    self:sendReq("active.ftyx.luckyreport",{},callback)
end

--飞艇演习 飞艇重生
function socketHelper:ftyx_rebirth(aid,callback)
    self:sendReq("active.ftyx.rebirth",{aid = aid},callback)
end

--飞艇演习 飞艇重生后能获得什么奖励
function socketHelper:ftyx_rebirthreward(aid,callback)
    self:sendReq("active.ftyx.rebirthreward",{aid = aid},callback)
end

--飞艇演习 领取任务奖励
function socketHelper:ftyx_task(idx,callback)
    self:sendReq("active.ftyx.task",{idx = idx},callback)
end

--飞艇演习 直购领奖
function socketHelper:ftyx_zgreward(rKey,callback)
    self:sendReq("active.ftyx.zgreward",{rKey = rKey},callback)
end

--飞艇演习 直购测试
function socketHelper:ftyx_testpay(product_name,callback)
    self:sendReq("pay.testpay",{product_name = product_name},callback)
end

-- 领地玩法 数据初始化 nr == 1 不领当前获得的奖励
function socketHelper:mechaGame_init(callback, noReward)
    self:sendReq("mechagame.opt.refresh",{nr=noReward},callback)
end

-- 领地玩法 召回
function socketHelper:mechaGame_back(boxId, callback)
    self:sendReq("mechagame.opt.back",{uboxid=boxId},callback)
end

-- 领地玩法 购买货船
function socketHelper:mechaGame_buyShip(callback)
    self:sendReq("mechagame.opt.buyShip",{},callback)
end

-- 领地玩法 采资源（自己领地）
function socketHelper:mechaGame_gather(callback, boxIdx, fleetNum)
    self:sendReq("mechagame.opt.gather",{idx=boxIdx, num=fleetNum},callback)
end

-- 领地玩法 抢夺资源（其他玩家领地）uid 被抢夺玩家的uid
function socketHelper:mechaGame_rob(callback, uid, boxIdx, fleetNum)
    self:sendReq("mechagame.opt.rob",{uid=uid, idx=boxIdx, num=fleetNum},callback)
end

-- 领地玩法 获取某个玩家的领地信息
function socketHelper:mechaGame_getResDetail(uid, callback)
    self:sendReq("mechagame.opt.getinfo",{uid=uid},callback)
end

-- 领地玩法 升级房子
function socketHelper:mechaGame_upHouse(callback)
    self:sendReq("mechagame.opt.levelup",{},callback)
end

-- 领地玩法 锁定箱子
function socketHelper:mechaGame_lockRes(boxIdx, callback)
    self:sendReq("mechagame.opt.lock",{idx=boxIdx},callback)
end

-- 领地玩法 刷新物资 refreshType 1 使用免费次数 2 使用钻石刷新
function socketHelper:mechaGame_refreshRes(refreshType, callback)
    self:sendReq("mechagame.opt.refreshBox",{type=refreshType},callback)
end

-- 领地玩法 获取可抢夺的资源列表 isSync 0 刷新 1 同步数据
function socketHelper:mechaGame_searchRes(callback, isSync)
    self:sendReq("mechagame.opt.refreshMain",{flag=isSync},callback)
end

-- 领地玩法 打关卡  idx 机甲id
function socketHelper:mechaGame_challenge(mechaId, callback)
    self:sendReq("mechagame.opt.challengebattle",{mecha=mechaId},callback)
end

-- 领地玩法 抢夺战斗
function socketHelper:mechaGame_fight(boxIdx, mechaId, callback)
    self:sendReq("mechagame.opt.battle",{idx=boxIdx, mecha=mechaId},callback)
end

-- 领地玩法 商店购买 shopIdx -- 商品索引  cidx -- 奖池索引  buyNum -- 购买数量
function socketHelper:mechaGame_shop(shopIdx, cidx, buyNum, callback)
    self:sendReq("mechagame.opt.shop",{idx=shopIdx, cidx=cidx, num=buyNum},callback)
end

--儿童节活动组 战斗
function socketHelper:etjtb_battle(params,callback)
    self:sendReq("active.etjtb.battle",params,callback)
end

--儿童节活动组 选择奖励
function socketHelper:etjtb_choose(idx,callback)
    self:sendReq("active.etjtb.choose",{idx = idx},callback)
end

--儿童节活动组 使用探照灯
function socketHelper:etjtb_light(idx,callback)
    self:sendReq("active.etjtb.light",{idx = idx},callback)
end

--儿童节活动组 领取探照灯
function socketHelper:etjtb_pickup(params,callback)
    self:sendReq("active.etjtb.pickup",params,callback)
end

--儿童节活动组 传送点开锁
function socketHelper:etjtb_rand(callback)
    self:sendReq("active.etjtb.rand",{},callback)
end

--儿童节活动组 首页
function socketHelper:etjtb_refresh(callback)
    self:sendReq("active.etjtb.refresh",{},callback)
end

--儿童节活动组 行走
function socketHelper:etjtb_search(params,callback)
    self:sendReq("active.etjtb.search",params,callback)
end

--儿童节活动组 一键探索
function socketHelper:etjtb_searchall(callback)
    self:sendReq("active.etjtb.searchall",{},callback)
end

--儿童节活动组 设置阵容
function socketHelper:etjtb_setinfo(params,callback)
    self:sendReq("active.etjtb.setinfo",params,callback)
end

--儿童节活动组 任务领奖
function socketHelper:etjtb_taskreward(params,callback)
    self:sendReq("active.etjtb.taskreward",params,callback)
end

--儿童节活动组 钻石购买行走道具
function socketHelper:etjtb_buy(callback,num)
    self:sendReq("active.etjtb.buy",{num = num},callback)
end

-- 灭世机甲 初始化
function socketHelper:mechaInit(callback)
    self:sendReq("mecha.opt.get",{},callback)  
end

-- 灭世机甲 装配核心
function socketHelper:mechaEquipCpu(callback,scid,coreid)
    self:sendReq("mecha.opt.coreopt",{scid=scid,coreid=coreid},callback)  
end

-- 灭世机甲 装配芯片
function socketHelper:mechaEquipCard(callback,option,scid,chipid,pos)
    self:sendReq("mecha.opt.chipscheme",{option=option,scid=scid,chipid=chipid,pos=pos},callback)  
end

-- 灭世机甲 芯片回收
function socketHelper:mechaCardSale(callback,clist)
    self:sendReq("mecha.opt.recovery",{clist=clist},callback)  
end

-- 灭世机甲 机甲升级
function socketHelper:mechaLvUp(callback,mid,res)
    self:sendReq("mecha.opt.lvup",{mid=mid,res=res},callback)  
end

-- 灭世机甲 机甲激活部位
function socketHelper:mechaPartActive(callback,mid,pos)
    self:sendReq("mecha.opt.activepos",{mid=mid,pos=pos},callback)  
end

-- 灭世机甲 方案操作   选择 添加 删除
function socketHelper:mechaPlanOperate(callback,option,scid,mid)
    self:sendReq("mecha.opt.choicescheme",{mid=mid,scid=scid,option=option},callback)  
end

-- 灭世机甲 建筑机甲展示
function socketHelper:mechaBuildShow(callback,mid)
    self:sendReq("mecha.opt.show",{mid=mid},callback)  
end

-- 灭世机甲 建筑机甲展示
function socketHelper:mechaCardLock(callback,chipid)
    self:sendReq("mecha.opt.corelock",{chipid=chipid},callback)  
end

-- 灭世机甲 控制室升级
function socketHelper:mechaControlUp(callback,cid,res)
    self:sendReq("mecha.opt.controlup",{cid=cid,res=res},callback)  
end

-- 灭世机甲 部位方向强化
function socketHelper:mechaPartUp(callback,mid,mp,study)
    self:sendReq("mecha.opt.upstudy",{mid=mid,mp=mp,study=study},callback)  
end

-- 灭世机甲 部位进阶
function socketHelper:mechaPartGrade(callback,mid,mp)
    self:sendReq("mecha.opt.advpart",{mid=mid,mp=mp},callback)  
end

-- 灭世机甲 部位技能重置
function socketHelper:mechaPartSkillReset(callback,mid)
    self:sendReq("mecha.opt.resetsk",{mid=mid},callback)  
end

-- 灭世机甲 部位技能选择
function socketHelper:mechaPartSkillSelect(callback,mid,mp,sid)
    self:sendReq("mecha.opt.choicesk",{mid=mid,mp=mp,sid=sid},callback)  
end

-- 机甲芯片改造 芯片属性上锁 chipid 芯片唯一id lockid 属性id
function socketHelper:mechaPr_lockAtt(callback,chipid,lockid)
    self:sendReq("mecha.opt.locked",{chipid=chipid,lockid=lockid},callback)  
end
-- 机甲芯片改造 洗练属性替换
function socketHelper:mechaPr_changeAtt(callback,chipid)
    self:sendReq("mecha.opt.change",{chipid=chipid},callback)  
end
-- 机甲芯片改造 属性洗练
function socketHelper:mechaPr_refineAtt(callback,chipid)
    self:sendReq("mecha.opt.succinct",{chipid=chipid},callback)  
end
-- 机甲芯片改造 安装程式
function socketHelper:mechaPr_equip(callback,chipid,progid)
    self:sendReq("mecha.opt.useprog",{chipid=chipid,progid=progid},callback)  
end
-- 机甲芯片改造 程式分解 {程式id=数量}
function socketHelper:mechaPr_destory(callback,proglist)
    self:sendReq("mecha.opt.resoprog",{proglist=proglist},callback)  
end

-- 活动 程式开发 刷新
function socketHelper:cskf_refresh(callback)
    self:sendReq("active.cskf.get",{},callback)
end

-- 活动 程式开发 抽奖
function socketHelper:cskf_draw(drawNum, callback, drawIndex)
    self:sendReq("active.cskf.lottery",{i=drawIndex},callback)
end

-- 活动 程式开发 买活动道具
function socketHelper:cskf_buyAcProp(buyNum, callback)
    self:sendReq("active.cskf.buypitem",{n=buyNum},callback)
end

-- 活动 程式开发 商店兑换
function socketHelper:cskf_shop(idx, exchangeNum, callback)
    self:sendReq("active.cskf.buyshop",{i=idx, n=exchangeNum},callback)
end

-- 活动 程式开发 抽奖记录
function socketHelper:cskf_drawRecord(callback)
    self:sendReq("active.cskf.getlog",{},callback)
end

-- 活动 程式开发 选择道具
function socketHelper:cskf_selectItem(index, callback)
    self:sendReq("active.cskf.omake",{i=index},callback)
end

-- function socketHelper:jyxz_refresh(callback)
--     self:sendReq("active.jyxz.get",{},callback)
-- end

-- 活动 军营箱子 钻石买礼包
function socketHelper:jyxz_buyGift(gid, callback)
    self:sendReq("active.jyxz.buybox",{idx=gid},callback)
end

-- 活动 军营箱子 领直购奖励
function socketHelper:jyxz_getZGReward(gid, callback)
    self:sendReq("active.jyxz.zgreward",{idx=gid},callback)
end

-- 活动 军营箱子 领排行奖励
function socketHelper:jyxz_getRankReward(callback)
    self:sendReq("active.jyxz.receive",{},callback)
end

-- 活动 军营箱子 获取排行榜
function socketHelper:jyxz_getRank(callback)
    self:sendReq("active.jyxz.getrank",{},callback)
end

-- 活动 军营箱子 选择
function socketHelper:jyxz_choice(cid, callback)
    self:sendReq("active.jyxz.choice",{cid=cid},callback)
end

--获取基地围墙初始化数据
function socketHelper:baseWallInitRequest(callback)
    self:sendReq("basewall.opt.get",{},callback)
end

function socketHelper:baseWallChangeRequest(wallId,callback)
    self:sendReq("basewall.opt.set",{wallId=wallId},callback)
end

--历久弥新
function socketHelper:ljmx_refresh(callback)
    self:sendReq("active.ljmx.refresh",{},callback)
end

function socketHelper:ljmx_bigreward(idx,callback)
    self:sendReq("active.ljmx.bigreward",{idx = idx},callback)
end

function socketHelper:ljmx_reward(day,idx,callback)
    self:sendReq("active.ljmx.reward",{day = day,idx = idx},callback)
end

--儿童节活动组 钻石购买行走道具
function socketHelper:jjjg_buy(callback,num)
    self:sendReq("active.jjjg.buy",{num = num},callback)
end

--聚沙成塔
function socketHelper:jsct_refresh(callback)
    self:sendReq("active.jsct.refresh",{},callback)
end

function socketHelper:jsct_choose(idx,pidx,callback)
    self:sendReq("active.jsct.choose",{idx = idx,pidx = pidx},callback)
end

function socketHelper:jsct_exchange(callback)
    self:sendReq("active.jsct.exchange",{},callback)
end

function socketHelper:jsct_reward(callback)
    self:sendReq("active.jsct.reward",{},callback)
end

function socketHelper:jsct_taskreward(idx,callback)
    self:sendReq("active.jsct.taskreward",{idx = idx},callback)
end


--军火转赠使用道具
function socketHelper:jhzz_useItem(num,callback)
    self:sendReq("active.jhzz",{action = "use",num = num},callback)
end

-- 活动 军火转赠
function socketHelper:jhzzSend(callback,action,method,sid,tuid,rank,user)
    local tb = {}
    tb["cmd"]="active.jhzz"
    tb["params"]={action=action,method=method,sid=sid,tuid=tuid,rank=rank,user=user}
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("活动 军火转赠",requestStr)
    self:sendRequest(requestStr,callback,tb["cmd"])
end

-- 军团副本扫荡
function socketHelper:achallengeBattleRaid(troop,callback)
    self:sendReq("achallenge.raid",troop,callback)
end
-- 一见倾心
function socketHelper:yjqx_refresh(callback)
    self:sendReq("active.yjqx.refresh",{},callback)
end

function socketHelper:yjqx_exchange(type,idx,callback)
    self:sendReq("active.yjqx.exchange",{type = type,idx = idx},callback)
end

function socketHelper:yjqx_lottery(callback)
    self:sendReq("active.yjqx.lottery",{},callback)
end

function socketHelper:yjqx_shop(idx,num,callback)
    self:sendReq("active.yjqx.shop",{num = num,idx = idx},callback)
end

function socketHelper:yjqx_taskreward(idx,callback)
    self:sendReq("active.yjqx.taskreward",{idx = idx},callback)
end

--机甲荣耀首页
function socketHelper:jjry_refresh(callback)
    self:sendReq("active.jjry.refresh",{},callback)
end

--机甲荣耀排行榜
function socketHelper:jjry_ranklist(callback)
    self:sendReq("active.jjry.ranklist",{},callback)
end

--机甲荣耀抽奖 
function socketHelper:jjry_lottery(num,callback)
    self:sendReq("active.jjry.lottery",{num = num},callback)
end

--机甲荣耀抽奖 记录
function socketHelper:jjry_lotteryreport(callback)
    self:sendReq("active.jjry.lotteryreport",{},callback)
end

--机甲荣耀抽奖 幸运记录
function socketHelper:jjry_luckyreport(callback)
    self:sendReq("active.jjry.luckyreport",{},callback)
end

--机甲荣耀 领取任务奖励
function socketHelper:jjry_task(tab,idx,callback)
    self:sendReq("active.jjry.task",{tab = tab,idx = idx},callback)
end

--机甲荣耀 直购领奖
function socketHelper:jjry_zgreward(rKey,callback)
    self:sendReq("active.jjry.zgreward",{rKey = rKey},callback)
end

--机甲荣耀 登录领奖
function socketHelper:jjry_loginreward(idx,day,callback)
    self:sendReq("active.jjry.loginreward",{idx = idx,day = day},callback)
end


function socketHelper:jjry_extrareward(callback)
    self:sendReq("active.jjry.extrareward",{},callback)
end


-- 天梯科技 数据初始化
function socketHelper:warTech_refresh(callback)
    self:sendReq("wartech.opt.get",{},callback)
end

-- 天梯科技 研究 techId:科技id propTb:消耗的道具列表
function socketHelper:warTech_study(techId, propTb, callback)
    self:sendReq("wartech.opt.levelup",{pid=techId, exp=propTb},callback)
end
-- 开箱子 战令 刷新
function socketHelper:crazyTankBP_refresh(callback)
    self:sendReq("crazytank.war.entry",{ops=G_getWeeTs(base.startTs)},callback)
end

-- 开箱子 战令 领取关卡战令
function socketHelper:crazyTankBP_draw(callback)
    self:sendReq("crazytank.war.draw",{},callback)
end

-- 开箱子 任务 领取任务奖励
-- t	int	1为每日，2为每周
-- s	int	任务id
function socketHelper:crazyTankTask_reward(t,s,callback)
    self:sendReq("crazytank.war.rwdraw",{t=t,s=s},callback)
end

-- 疯狂坦克 任务 领取任务进度奖励
-- t	int	1为每日，2为每周
-- s	int	奖励id
function socketHelper:crazyTankTask_proReward(t,s,callback)
    self:sendReq("crazytank.war.plan",{t=t,s=s},callback)
end

--双人成行 初始化
function socketHelper:srcx_get(pid,gid,callback)
    self:sendReq("active.srcx.get",{pid=pid,gid=gid},callback)
end
--【战略中心】初始化数据
function socketHelper:strategyCenterInit(callback)
    local tb = {
        cmd = "strategy.get",
        params = {}
    }
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("【战略中心】初始化数据", requestStr)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

--双人成行 不拼单直接购买
function socketHelper:srcx_buy(pid,num,callback)
    self:sendReq("active.srcx.buy",{pid=pid,num=num},callback)
end
--【战略中心】基础战略经验转换
function socketHelper:strategyCenterExpTransform(callback)
    local tb = {
        cmd = "strategy.basic.tranexp",
        params = {}
    }
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("【战略中心】基础战略经验转换", requestStr)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

--双人成行 发起拼单
function socketHelper:srcx_start(pid,callback)
    self:sendReq("active.srcx.start",{pid=pid},callback)
end

--双人成行 取消拼单
function socketHelper:srcx_cancel(id,callback)
    self:sendReq("active.srcx.cancel",{id=id},callback)
end

--双人成行 参与拼单
function socketHelper:srcx_join(pid,gid,callback)
    self:sendReq("active.srcx.join",{pid=pid,gid=gid},callback)
end

--双人成行 领取道具
function socketHelper:srcx_drawReward(gid,callback)
    self:sendReq("active.srcx.reward",{gid=gid},callback)
end

-- 鱼跃龙门 刷新
function socketHelper:yylm_get(callback)
    self:sendReq("active.yylm.get",{},callback)
end

-- 鱼跃龙门 投入锦鲤券 num -- 投入数量
function socketHelper:yylm_put(num,callback)
    self:sendReq("active.yylm.put",{n=num},callback)
end

-- 王者之争 外围初始化
function socketHelper:kingBattleSign(callback)
    self:sendReq("kingbattle.opt.apply",{},callback)
end

-- -- 王者之争 小组赛赛程表
-- function socketHelper:kingBattleScheduleTeam(callback)
--     self:sendReq("kingbattle.opt.teamschedule",{},callback)
-- end

-- -- 王者之争 淘汰赛赛程表
-- function socketHelper:kingBattleScheduleKing(callback)
--     self:sendReq("kingbattle.opt.kingschedule",{},callback)
-- end

-- 王者之争 报名军团排行
function socketHelper:kingBattleSignRank(callback)
    self:sendReq("kingbattle.opt.applyRank",{},callback)
end

-- 王者之争 竞猜初始化
function socketHelper:kingBattleBetInit(callback)
    self:sendReq("kingbattle.opt.gets",{},callback)
end

-- 王者之争 竞猜胜负下注"day":1,"groupId":1,"wins":2,"num":100
function socketHelper:kingBattleBetDown(callback,day,groupId,wins,num)
    self:sendReq("kingbattle.opt.guess",{day=day,groupId=groupId,wins=wins,num=num},callback)
end
-- 王者之争 猜冠军
function socketHelper:kingBattleBetVictor(callback,platid,zid,aid,num)
    self:sendReq("kingbattle.opt.bet",{platid=platid,zid=zid,aid=aid,num=num},callback)
end

-- 王者之争 科技初始化
function socketHelper:kingBattleTechInit(callback)
    self:sendReq("kingbattle.tech.get",{},callback)
end

-- 王者之争 科技升级
function socketHelper:kingBattleTechLevelUp(callback,techType,techId,unum)
    self:sendReq("kingbattle.tech.uplvl",{techType=techType,techId=techId,unum=unum},callback)
end

-- 王者之争 科技推荐
function socketHelper:kingBattleTechFocus(callback,techId)
    self:sendReq("kingbattle.tech.focus",{techId=techId},callback)
end

-- 王者之争 熔炉投入
function socketHelper:kingBattleTechProduce(callback,num)
    self:sendReq("kingbattle.tech.produce",{num=num},callback)
end

-- 王者之争 熔炉收集
function socketHelper:kingBattleTechGet(callback)
    self:sendReq("kingbattle.tech.collect",{},callback)
end

-- 王者之争 战令初始化
function socketHelper:kingBattleOrderInit(callback)
    self:sendReq("kingbattle.active.refresh",{},callback)
end

-- 王者之争 战令领取记录
function socketHelper:kingBattleOrderLog(callback)
    self:sendReq("kingbattle.active.getReportLog",{},callback)
end

-- 王者之争 战令一键领取
function socketHelper:kingBattleOrderGet(callback)
    self:sendReq("kingbattle.active.get",{},callback)
end

-- 王者之争 购买积分
function socketHelper:kingBattleOrderBuy(id,num,callback)
    self:sendReq("kingbattle.active.buy",{id=id,num=num},callback)
end

-- 王者之争 解锁荣耀
function socketHelper:kingBattleOrderUnlock(i, gem, callback)
    self:sendReq("kingbattle.active.testbuybig",{i=i,gem=gem},callback)
end

-- 王者之争 领取荣耀奖励
function socketHelper:kingBattleOrderBig(i, callback)
    self:sendReq("kingbattle.active.big",{i=i},callback)
end
 
----------------- 以下为王者之争内核（海域争霸老接口，为了区分逻辑，重新命名，业务逻辑都一样）-----------------
-- 王者之争内核 初始化
function socketHelper:kingBattleInit(callback)
    self:sendReq("kingbattle.opt.refresh",{},callback)
end

-- 王者之争内核 获取设置部队信息
function socketHelper:kingBattleGetTroop(callback)
    self:sendReq("kingbattle.opt.get",{},callback)
end

-- 王者之争内核 设置进攻部队
function socketHelper:kingBattleSetTroop1(callback,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_kingBattle1)
    self:sendReq("kingbattle.opt.setattack",tb,callback)
end

-- 王者之争内核 设置防守部队
function socketHelper:kingBattleSetTroop2(callback,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_kingBattle2)
    self:sendReq("kingbattle.opt.setdeftroops",tb,callback)
end

-- 王者之争内核 设置防守后备池
function socketHelper:kingBattleSetTroop3(callback,fleetinfo)
    self:sendReq("kingbattle.opt.setreserve",{fleetinfo=fleetinfo},callback)
end

-- 王者之争内核 设置防守人员
function socketHelper:kingBattleSetDefender(callback,bid,mid,rg)
    self:sendReq("kingbattle.opt.setdefender",{bid=bid,mid=mid,rg=rg},callback)
end

-- 王者之争内核 钻石恢复部队
function socketHelper:kingBattleResume(callback)
    self:sendReq("kingbattle.opt.recovery",{},callback)
end

-- 王者之争内核 选择技能
-- opt: 1=装备技能 0=卸载技能 2=使用技能 
function socketHelper:kingBattleSkill(callback,sid,opt,build,line)
    self:sendReq("kingbattle.opt.choicesk",{sid=sid,opt=opt,buildid=build,line=line},callback)
end

-- 王者之争内核 选择路线
function socketHelper:kingBattleSetLine(callback,line)
    self:sendReq("kingbattle.opt.seleline",{line=line},callback)
end

-- -- 王者之争内核 进入地图初始化
-- function socketHelper:kingBattleMapInit(callback,line,build,d)
--     self:sendReq("kingbattle.opt.getmapview",{line=line,build=build,d=d},callback)
-- end

-- 王者之争内核 自动设置防守成员
function socketHelper:kingBattleMapAuto(callback,line)
    self:sendReq("kingbattle.opt.autosetdef",{line=line},callback)
end

-- -- 王者之争内核 查看指定建筑成员信息
-- function socketHelper:kingBattleMapGetUserInfo(callback,build)
--     self:sendReq("kingbattle.opt.getuinfo",{build=build},callback)
-- end

-- 王者之争内核 获取本军团的成员列表
function socketHelper:kingBattleMapMemberList(callback)
    self:sendReq("kingbattle.opt.memberlist",{},callback)
end

-- -- 王者之争内核 对阵、任务初始化
-- function socketHelper:kingBattleTaskInit(callback)
--     self:sendReq("kingbattle.opt.getrelist",{},callback)
-- end

-- 王者之争内核 领取任务奖励
function socketHelper:kingBattleTaskReward(callback,tid,idx)
    self:sendReq("kingbattle.opt.task",{tid=tid,idx=idx},callback)
end

-- 王者之争内核 商店兑换
function socketHelper:kingBattleShopBuy(callback,i,n)
    self:sendReq("kingbattle.opt.exchange",{i=i,n=n},callback)
end

-- -- 王者之争内核 排行榜初始化
-- function socketHelper:kingBattleRankList(callback)
--     self:sendReq("kingbattle.opt.ranklist",{},callback)
-- end

-- 王者之争内核 当前我方所有buff
function socketHelper:kingBattleBuffList(callback)
    self:sendReq("kingbattle.opt.getskill",{},callback)
end

-- 王者之争内核 攻击
function socketHelper:kingBattleAttack(callback,bid)
    self:sendReq("kingbattle.opt.attack",{bid=bid},callback)
end

-- 王者之争内核 路线人数
function socketHelper:kingBattleRoadInfo(callback)
    self:sendReq("kingbattle.opt.roadInfo",{},callback)
end

-- 王者之争内核 请求技能列表
function socketHelper:kingBattleGetSkill(callback)
    self:sendReq("kingbattle.opt.getskill",{},callback)
end

-- 王者之争内核 通知后端建筑燃烧
function socketHelper:kingBattleBuildFireToServer(callback,bid,aid,buildid,matchinfo,dbuild,fleetInfo,repair)
    self:sendReq("kingbattle.opt.burning",{bid=bid,aid=aid,buildid=buildid,matchinfo=matchinfo,dbuild=dbuild,fleetInfo=fleetInfo,repair=repair},callback)
end
----------------- 以上为王者之争内核（海域争霸老接口，为了区分逻辑，重新命名，业务逻辑都一样）-----------------

-- 玩法整合 神秘海域扫荡
function socketHelper:playIntegrate_raid_awExplore(callback,free,b)
    self:sendReq("funmerge.integration.searaid",{free=free,b=b},callback)
end

-- 玩法整合 航海锦标赛一键领奖
function socketHelper:playIntegrate_tacLottery(callback)
    self:sendReq("funmerge.integration.treasurerwd",{},callback)
end

-- 活动星外来客 初始化
function socketHelper:acXwlk_Init(callback)
    self:sendReq("active.xwlk.refresh",{},callback)
end

-- 活动星外来客 累充领奖
function socketHelper:acXwlk_Reward(callback,idx)
    self:sendReq("active.xwlk.reward",{idx=idx},callback)
end

-- 活动星外来客 排行榜数据
function socketHelper:acXwlk_RankList(callback)
    self:sendReq("active.xwlk.ranklist",{},callback)
end

-- 活动星外来客 任务领奖
function socketHelper:acXwlk_TaskReward(callback,idx)
    self:sendReq("active.xwlk.taskreward",{idx=idx},callback)
end

-- 活动星外来客 商店购买
function socketHelper:acXwlk_ShopBuy(callback,idx,num,cost)
    self:sendReq("active.xwlk.shop",{idx=idx,num=num,cost=cost},callback)
end

-- 活动芯片录入 刷新
function socketHelper:xplr_get(callback)
    self:sendReq("active.xplr.get",{},callback)
end

-- 活动芯片录入 领累计充值奖励
function socketHelper:xplr_getRechargeR(boxIndex, callback)
    self:sendReq("active.xplr.rechargerew",{rid=boxIndex},callback)
end

-- 活动芯片录入 选择
function socketHelper:xplr_select(cordIdx, callback)
    self:sendReq("active.xplr.choice",{core=cordIdx},callback)
end

-- 活动芯片录入 领抽奖进度奖励
function socketHelper:xplr_getDrawR(boxIndex, callback)
    self:sendReq("active.xplr.drawrew",{rid=boxIndex},callback)
end

-- 活动芯片录入 抽奖记录
function socketHelper:xplr_log(callback)
    self:sendReq("active.xplr.getlog",{},callback)
end

-- 活动芯片录入 抽奖
function socketHelper:xplr_draw(drawTimes, usegem, callback)
    local ptb = {num=drawTimes, usegem=usegem}
    self:sendReq("active.xplr.lottery",ptb,callback)
end

-- -- 活动异种入侵 刷新
function socketHelper:yzrq_refresh(callback)
    self:sendReq("active.yzrq.get",{},callback)
end

-- 活动异种入侵 领特权奖励
function socketHelper:yzrq_priReward(callback)
    self:sendReq("active.yzrq.vreward",{},callback)
end

-- 活动异种入侵 兑换奖励
function socketHelper:yzrq_exchange(callback, idx, num)
    self:sendReq("active.yzrq.exchange",{idx=idx, num=num},callback)
end

-- 活动异种入侵 情报站奖励
function socketHelper:yzrq_getrwd(callback, idx)
    self:sendReq("active.yzrq.getrwd",{idx=idx},callback)
end

--【战略中心】派遣将领
--@hidTb : 要派遣的将领id
function socketHelper:strategyCenterHeroDispatch(callback, hidTb)
    local tb = {
        cmd = "strategy.basic.shero",
        params = { h = hidTb }
    }
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("【战略中心】派遣将领", requestStr)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

--【战略中心】领取派遣奖励
function socketHelper:strategyCenterRewardDispatch(callback)
    local tb = {
        cmd = "strategy.basic.heroreward",
        params = {}
    }
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("【战略中心】领取派遣奖励", requestStr)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

--【战略中心】基础/巅峰战略洗点
--@tabType : 1-基础战略，2-巅峰战略
function socketHelper:strategyCenterResetPoint(callback, tabType)
    local tb = {
        cmd = "",
        params = {}
    }
    if tabType == 1 then
        tb.cmd = "strategy.basic.wash"
    elseif tabType == 2 then
        tb.cmd = "strategy.peak.wash"
    end
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    if tabType == 1 then
        print("【战略中心】基础战略洗点", requestStr)
    elseif tabType == 2 then
        print("【战略中心】巅峰战略洗点", requestStr)
    end
    self:sendRequest(requestStr, callback, tb["cmd"])
end

--【战略中心】基础/巅峰战略技能升级
--@tabType : 1-基础战略，2-巅峰战略
--@skillId : 技能id
function socketHelper:strategyCenterSkillUpgrade(callback, tabType, skillId, num)
    local tb = {
        cmd = "",
        params = { sid = skillId, num = num }
    }
    if tabType == 1 then
        tb.cmd = "strategy.basic.basicskill"
    elseif tabType == 2 then
        tb.cmd = "strategy.peak.peakskill"
    end
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    if tabType == 1 then
        print("【战略中心】基础战略技能升级", requestStr)
    elseif tabType == 2 then
        print("【战略中心】巅峰战略技能升级", requestStr)
    end
    self:sendRequest(requestStr, callback, tb["cmd"])
end

--【战略中心】巅峰战略升级
function socketHelper:strategyCenterPeakednessUpgrade(callback)
    local tb = {
        cmd = "strategy.peak.upgrade",
        params = {}
    }
    self:addBaseInfo(tb)
    local requestStr = G_Json.encode(tb)
    print("【战略中心】巅峰战略升级", requestStr)
    self:sendRequest(requestStr, callback, tb["cmd"])
end

-- 银龙部队 刷新
function socketHelper:ylbd_get(callback)
    self:sendReq("active.ylbd.get",{},callback)
end

-- 银龙部队 领成就奖励
function socketHelper:ylbd_achiR(atype, ahid, callback)
    self:sendReq("active.ylbd.achieve",{atype=atype, ahid=ahid},callback)
end

-- 银龙部队 进攻记录
function socketHelper:ylbd_atkLog(callback)
    self:sendReq("active.ylbd.attacklog",{},callback)
end

-- 银龙部队 排行榜数据
function socketHelper:ylbd_rank(callback)
    self:sendReq("active.ylbd.getrank",{},callback)
end

-- 银龙部队 进攻召唤boss
function socketHelper:ylbd_atkBigBoss(callback)
    self:sendReq("active.ylbd.battle",{},callback)
end

-- 银龙部队 召唤boss
function socketHelper:ylbd_callBoss(callback)
    self:sendReq("active.ylbd.callBoss",{},callback)
end

-- 银龙部队 购买进攻次数
function socketHelper:ylbd_buyAtk(callback)
    self:sendReq("active.ylbd.buyAttack",{},callback)
end

-- 银龙部队 设置召唤boss进攻阵容
function socketHelper:ylbd_setTroops(troops, callback)
    self:sendReq("active.ylbd.setinfo",troops,callback)
end

-- 银龙部队 分享地图boss
function socketHelper:ylbd_shareBoss(uidTb, callback)
    self:sendReq("active.ylbd.invite",{muids=uidTb},callback)
end

-- 银龙部队 已经分享的玩家列表
function socketHelper:ylbd_sharedList(callback)
    self:sendReq("active.ylbd.memberlist",{},callback)
end

-- 银龙部队 购买兵力值
function socketHelper:ylbd_buyEnergy(callback)
    self:sendReq("active.ylbd.buyEnergy",{},callback)
end

-- 银龙部队 搜索怪物
function socketHelper:ylbd_search(callback)
    self:sendReq("active.ylbd.monster",{},callback)
end

-- 银龙部队 被分享的boss列表
function socketHelper:ylbd_otherBossList(callback)
    self:sendReq("active.ylbd.inviteList",{},callback)
end

-- 银龙部队 地图小怪详情 mid -- 坐标的唯一id
function socketHelper:ylbd_monsterInfo(mid, callback)
    self:sendReq("active.ylbd.getmonster",{mid=mid},callback)
end

-- 活动幽灵船 刷新任务
function socketHelper:acYlc_retask(rid,callback)
    self:sendReq("active.ylc.retask",{rid=rid},callback)
end

-- 活动幽灵船 get
function socketHelper:acYlc_get(callback)
    self:sendReq("active.ylc.get",{},callback)
end

-- 活动幽灵船 刷新全部任务
function socketHelper:acYlc_refreshall(callback)
    self:sendReq("active.ylc.refreshall",{},callback)
end

-- 活动幽灵船 领取任务奖励
function socketHelper:acYlc_getrwd(idx,callback)
    self:sendReq("active.ylc.getrwd",{idx=idx},callback)
end

-- 活动幽灵船 商店买
function socketHelper:acYlc_shopBuy(sid,num,callback)
    self:sendReq("active.ylc.buy",{sid=sid,num=num},callback)
end

-- 活动幽灵船 召唤集结boss
function socketHelper:acYlc_call(callback)
    self:sendReq("active.ylc.call",{},callback)
end

-- 活动幽灵船 发起集结
function socketHelper:ylcGatherCreate(callback,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    local troopsTb={targetid=targetid,tidx=tidx,idx=idx,fleetinfo=fleet,hero=hero,equip=equip,plane=plane,sequipSkill=equipSkill,at=aiTroop,heroList=heroList}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_armyGather)
    self:sendReq("active.ylc.gather",troopsTb,callback)
end

-- 活动幽灵船 集结列表
function socketHelper:acYlc_gatherlist(callback)
    self:sendReq("active.ylc.gatherlist",{},callback)
end

-- 活动幽灵船 队员退出
function socketHelper:acYlc_quit(callback,guid)
    self:sendReq("active.ylc.quit",{guid=guid},callback)
end

-- 活动幽灵船 集结详细
function socketHelper:acYlc_detail(callback,guid)
    self:sendReq("active.ylc.detail",{guid=guid},callback)
end

-- 活动幽灵船 队长解散
function socketHelper:acYlc_dissolve(callback)
    self:sendReq("active.ylc.dissolve",{},callback)
end

-- 活动幽灵船 队长踢人
function socketHelper:acYlc_remove(callback,mid)
    self:sendReq("active.ylc.remove",{mid=mid},callback)
end

-- 活动幽灵船 全军团的集结队列
function socketHelper:acYlc_getqueues(callback)
    self:sendReq("active.ylc.getqueues",{},callback)
end

-- 活动幽灵船 集结加速
function socketHelper:acYlc_speed(callback,usegem)
    self:sendReq("active.ylc.speed",{usegem=usegem},callback)
end

--轮盘宝箱 抽奖
function socketHelper:lpbx_lottery(params,callback)
    self:sendReq("active.lpbx.lottery",params,callback)
end

--轮盘宝箱 抽奖记录
function socketHelper:lpbx_getlog(callback)
    self:sendReq("active.lpbx.getlog",{},callback)
end

-- 活动群岛占领 get
function socketHelper:acQdzl_get(callback)
    self:sendReq("active.qdzl.get",{},callback)
end

-- 活动群岛占领 选择奖励类型
function socketHelper:acQdzl_choose(cid,callback)
    self:sendReq("active.qdzl.choose",{cid=cid},callback)
end

-- 活动群岛占领 抽奖
function socketHelper:acQdzl_lottery(sid,isFree,callback)
    local free
    if isFree == true then
        free = 1
    end
    self:sendReq("active.qdzl.lottery",{sid=sid,free=free},callback)
end

-- 活动群岛占领 receive
function socketHelper:acQdzl_receive(callback)
    self:sendReq("active.qdzl.receive",{},callback)
end

-- 军营总动员 任务奖励
function socketHelper:jyzdy_task(day,i,callback)
    self:sendReq("active.jyzdy.task",{day=day,i=i},callback)
end

-- 军营总动员 进度奖励
function socketHelper:jyzdy_reward(i,check,callback)
    self:sendReq("active.jyzdy.reward",{check=check,i=i},callback)
end

-- 船坞改造厂 初始化
function socketHelper:dockRefitInit(callback)
    self:sendReq("dockrefit.develop.get",{},callback)
end

-- 船坞改造厂 商店购买
function socketHelper:dockRefitShopBuy(callback,shop,id,num,useprop)
    self:sendReq("dockrefit.develop.shopbuy",{shop=shop,id=id,num=num,useprop=useprop},callback)
end

-- 船坞改造厂 碎片合成
function socketHelper:dockRefitCompose(callback,id)
    self:sendReq("dockrefit.develop.compose",{id=id},callback)
end

-- 船坞改造厂 武器升级
function socketHelper:dockRefitAddExp(callback,wid,pid,num)
    self:sendReq("dockrefit.develop.addexp",{wid=wid,pid=pid,num=num},callback)
end

-- 船坞改造厂 武器进阶
function socketHelper:dockRefitAdvanced(callback,wid,sid)
    self:sendReq("dockrefit.develop.advanced",{wid=wid,sid=sid},callback)
end

-- 船坞改造厂 武器分解
function socketHelper:dockRefitDecompose(callback,fid,num)
    self:sendReq("dockrefit.develop.decompose",{fid=fid,num=num},callback)
end

-- 船坞改造厂 炮口升级洗练上限
function socketHelper:dockRefitUpSkills(callback,wid,sid,uplvl)
    self:sendReq("dockrefit.develop.upskills",{wid=wid,sid=sid,uplvl=uplvl},callback)
end

-- 船坞改造厂 领取图鉴奖励
function socketHelper:dockRefitBookReward(callback,wid,method)
    self:sendReq("dockrefit.develop.book",{wid=wid,method=method},callback)
end

-- 船坞改造厂 装备武器
function socketHelper:dockRefitWeaponEquip(callback,wlist)
    self:sendReq("dockrefit.develop.use",{wlist=wlist},callback)
end

-- 船坞改造厂 炮口洗练
function socketHelper:dockRefitWeaponPurify(callback,wid)
    self:sendReq("dockrefit.develop.succ",{wid=wid},callback)
end

-- 船坞改造厂 炮口洗练保存
function socketHelper:dockRefitWeaponPurifySave(callback,wid)
    self:sendReq("dockrefit.develop.usesucc",{wid=wid},callback)
end

-- 船坞改造厂 炮口更换炮弹
function socketHelper:dockRefitWeaponChangeBullet(callback,wid,sid)
    self:sendReq("dockrefit.develop.changeskill",{wid=wid,sid=sid},callback)
end

-- 船坞改造厂 抽奖
function socketHelper:dockRefitLottery(callback,usegem,free,num)
    self:sendReq("dockrefit.develop.draw",{usegem=usegem,free=free,num=num},callback)
end

-- 船坞改造厂 领取抽奖宝箱
function socketHelper:dockRefitLotteryBox(callback,num)
    self:sendReq("dockrefit.develop.drawbd",{num=num},callback)
end

-- 海底蓝洞 初始化
function socketHelper:blueCaveInit(callback)
    self:sendReq("dockrefit.bluecave.get",{},callback)
end

-- 海底蓝洞 设置部队
function socketHelper:blueCaveSetTroop(callback,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_blueCave)
    self:sendReq("dockrefit.bluecave.settroops",tb,callback)
end

-- 海底蓝洞 攻打关卡
function socketHelper:blueCaveBattle(callback)
    self:sendReq("dockrefit.bluecave.battle",{},callback)
end

-- 海底蓝洞 选择buff
function socketHelper:blueCaveChooseBuff(callback,id)
    self:sendReq("dockrefit.bluecave.choosebuff",{id=id},callback)
end

-- 海底蓝洞 排行榜数据
function socketHelper:blueCaveRankList(callback)
    self:sendReq("dockrefit.bluecave.getrank",{},callback)
end

-- 海底蓝洞 重置关卡
function socketHelper:blueCaveReset(callback)
    self:sendReq("dockrefit.bluecave.reset",{},callback)
end

-- 海底蓝洞 购买重置次数
function socketHelper:blueCaveBuyResetNum(callback)
    self:sendReq("dockrefit.bluecave.buyatt",{},callback)
end

-- 海底蓝洞 购买重置次数
function socketHelper:blueCaveTroopExchangeFleet(callback,line)
    self:sendReq("dockrefit.bluecave.changetroops",{line=line},callback)
end

--超装组件_选择奖励
function socketHelper:czzj_choose(cid,callback)
    self:sendReq("active.czzj.choose",{cid = cid},callback)
end

-- 战略部署排行榜
function socketHelper:zlbs_rank(callback)
    self:sendReq("active.zlbs.ranklist",{},callback)
end

-- 战略部署领取奖励
function socketHelper:zlbs_reward(id,callback)
    self:sendReq("active.zlbs.reward",{id=id},callback)
end

--月度充值活动升级奖励
function socketHelper:ydcz_rewardUp(callback)
    self:sendReq("active.ydcz.rewardUp",{},callback)
end

-- 称号系统 初始化
function socketHelper:roleTitle_init(callback)
    self:sendReq("roletitle.opt.get",{},callback)
end

-- 称号系统 装备称号
function socketHelper:roleTitle_set(callback,titleId)
    self:sendReq("roletitle.opt.set",{titleId=titleId},callback)
end

--封锁红海本服成就奖励
function socketHelper:fshh_killrew(tid2,callback)
    self:sendReq("active.fshh.killrew",{tid2 = tid2},callback)
end

--封锁红海领取任务奖励
function socketHelper:fshh_task(tid1,callback)
    self:sendReq("active.fshh.task",{tid1 = tid1},callback)
end

--封锁红海攻打战舰
function socketHelper:fshh_attack(shipid,atp,callback)
    self:sendReq("active.fshh.attack",{shipid = shipid,atp = atp},callback)
end

--封锁红海购买观察次数
function socketHelper:fshh_buyfind(callback)
    self:sendReq("active.fshh.buyfind",{},callback)
end

--封锁红海观察
function socketHelper:fshh_find(shipid,callback)
    self:sendReq("active.fshh.find",{shipid=shipid},callback)
end

--封锁红海开局
function socketHelper:fshh_opening(callback)
    self:sendReq("active.fshh.opening",{},callback)
end

--封锁红海 充值领奖
function socketHelper:fshh_recharge(callback)
    self:sendReq("active.fshh.recharge",{},callback)
end

--封锁红海 排行榜
function socketHelper:fshh_getrank(callback)
    self:sendReq("active.fshh.getrank",{},callback)
end

--封锁红海 排行榜
function socketHelper:fshh_get(callback)
    self:sendReq("active.fshh.get",{},callback)
end

--对对碰重投
function socketHelper:ddp_reset(locked,callback)
    self:sendReq("active.ddp.reset",{locked = locked},callback)
end

--对对碰购买精致摇杆
function socketHelper:ddp_buy(num,callback)
    self:sendReq("active.ddp.buy",{num=num},callback)
end

--对对碰选择分数
function socketHelper:ddp_select(slt,callback)
    self:sendReq("active.ddp.select",{slt=slt},callback)
end

--对对碰投掷
function socketHelper:ddp_roll(t,callback)
    self:sendReq("active.ddp.roll",{},callback)
end

--对对碰排行榜领奖
function socketHelper:ddp_receive(rtype,callback)
    self:sendReq("active.ddp.receive",{rtype=rtype},callback)
end

--对对碰排行榜
function socketHelper:ddp_getrank(callback)
    self:sendReq("active.ddp.getrank",{},callback)
end

--对对碰get
function socketHelper:ddp_get(callback)
    self:sendReq("active.ddp.get",{},callback)
end

--对对碰重开
function socketHelper:ddp_finish(callback)
    self:sendReq("active.ddp.finish",{},callback)
end

--结束本轮
function socketHelper:ddp_endround(callback)
    self:sendReq("active.ddp.endround",{},callback)
end

--对对碰引导
function socketHelper:ddp_guide(idx,callback)
    self:sendReq("active.ddp.guide",{idx=idx},callback)
end

--对对碰购买重投道具
function socketHelper:ddp_buyR(num,callback)
    self:sendReq("active.ddp.buyR",{num=num},callback)
end

--船坞专精 抽奖记录
function socketHelper:cwzj_getlog(callback)
    self:sendReq("active.cwzj.getlog",{},callback)
end

-- 船坞专精 抽奖
function socketHelper:cwzj_lottery(num, callback)
    self:sendReq("active.cwzj.lottery",{num=num},callback)
end

-- 船坞专精 自选
-- color 颜色格子对应关系1,2,3= {"blue","Purple","Orange"}
-- "idx":[1,2,3]  对应颜色格子配置的key
function socketHelper:cwzj_select(colorIdx, idxTb, callback)
    self:sendReq("active.cwzj.select",{color=colorIdx, idx=idxTb},callback)
end

-- 船坞专精任务奖励
function socketHelper:cwzj_task(id, num, cids, callback)
    self:sendReq("active.cwzj.task",{id=id, num=num, cids=cids},callback)
end

-- 欧洲杯特权礼包 测试直购
function socketHelper:sjbVIPBuyTest(callback, rkey)
    self:sendReq("active.sjbqd.testCharge",{rkey = rkey},callback)
end

-- 欧洲杯特权礼包 领取奖励
function socketHelper:sjbqd_receive(callback, idx)
    self:sendReq("active.sjbqd.receive",{idx = idx},callback)
end

-- 狭路相逢 初始化
function socketHelper:narrowBattleInit(callback)
    self:sendReq("narrow.war.crossinit",{},callback)
end

-- 狭路相逢 设置部队
function socketHelper:narrowBattleSetTroops(callback,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local tb={fleetinfo=fleetinfo,hero=hero,equip=equip,plane=plane,sequipSkill=sequipSkill,at=at,heroList=heroList}
    tb=GF_reqAddTroops(tb, G_FIGHT_TYPE_narrowBattle)
    self:sendReq("narrow.war.setinfo",tb,callback)
end

-- 狭路相逢 设置线路
function socketHelper:narrowBattleSetLine(callback,line,taruid)
    self:sendReq("narrow.war.setline",{line=line,taruid=taruid},callback)
end

-- 狭路相逢 商店购买
function socketHelper:narrowBattleShopBuy(callback,sid,num)
    self:sendReq("narrow.war.buy",{sid=sid,num=num},callback)
end

-- 狭路相逢 部队操作日志
function socketHelper:narrowBattleOperateLog(callback)
    self:sendReq("narrow.war.getlinelog",{},callback)
end

-- 狭路相逢 获取部署信息数据
function socketHelper:narrowBattleGetTeamInf(callback)
    self:sendReq("narrow.war.getuserinfo",{},callback)
end

-- 狭路相逢 他人部队数据
function socketHelper:narrowBattleGetOtherTroop(callback,taruid)
    self:sendReq("narrow.war.gettroops",{taruid=taruid},callback)
end

-- 狭路相逢 战报数据
function socketHelper:narrowBattleReportList(callback,round,sence)
    self:sendReq("narrow.war.report",{round=round,sence=sence},callback)
end

-- 狭路相逢 排行榜
function socketHelper:narrowBattleRankList(callback)
    self:sendReq("narrow.war.rank",{},callback)
end

-- 狭路相逢 领取个人击杀奖励
function socketHelper:narrowBattleKillReward(callback,ids)
    self:sendReq("narrow.war.killreward",{ids=ids},callback)
end

-- 狭路相逢 领取小组排名奖励
function socketHelper:narrowBattleRankReward(callback,rank)
    self:sendReq("narrow.war.rankreward",{rank=rank},callback)
end

-- 狭路相逢 领取退回的船
function socketHelper:narrowBattleAddTank(callback)
    self:sendReq("narrow.war.addtank",{},callback)
end

-- 军旅宿舍 仿生聚能 升级
function socketHelper:armyUniformUp_lv(callback,aid)
    self:sendReq("armyuniform.aum.plevelup",{aid=aid},callback)
end

-- 军旅宿舍 仿生聚能 进阶
function socketHelper:armyUniformUp_adv(callback,aid)
    self:sendReq("armyuniform.aum.pupgrade",{aid=aid},callback)
end

-- 军旅宿舍 仿生聚能 领取围墙奖励
function socketHelper:armyUniformUp_rwd(callback,sid)
    self:sendReq("armyuniform.aum.preward",{sid=sid},callback)
end

-- 活动 下水试航 刷新
function socketHelper:xssh_refresh(callback)
    self:sendReq("active.xssh.get",{},callback)
end

-- 活动 下水试航 捐资源 
function socketHelper:xssh_donate(rType, time, callback)
    self:sendReq("active.xssh.dn",{t=rType, n=time},callback)
end

-- 活动 下水试航 领评分奖励
function socketHelper:xssh_scoreR(idx, callback)
    self:sendReq("active.xssh.sreward",{i=idx},callback)
end

-- 活动 下水试航 钻石买礼包
function socketHelper:xssh_buyGift(gid, callback)
    self:sendReq("active.xssh.buy",{i=gid},callback)
end

-- 活动 下水试航 领直购奖励
function socketHelper:xssh_getZGReward(gid, callback)
    self:sendReq("active.xssh.zgreward",{i=gid},callback)
end

-- 活动 下水试航 领排行奖励
function socketHelper:xssh_getRankReward(callback)
    self:sendReq("active.xssh.ranking",{},callback)
end

-- 活动 下水试航 获取排行榜
function socketHelper:xssh_getRank(callback)
    self:sendReq("active.xssh.getrank",{},callback)
end

-- 活动 仿生聚能炉 抽奖
function socketHelper:fsjnl_lottery(callback,num,free)
    self:sendReq("active.fsjnl.lottery",{num=num,free=free},callback)
end

-- 活动 仿生聚能炉 购买抽奖道具
function socketHelper:fsjnl_lotteryBuyItem(callback,num)
    self:sendReq("active.fsjnl.buy",{num=num},callback)
end

-- 活动 仿生聚能炉 抽奖记录
function socketHelper:fsjnl_lotteryLog(callback,num)
    self:sendReq("active.fsjnl.getlog",{num=num},callback)
end

-- 活动 仿生聚能炉 任务领奖
function socketHelper:fsjnl_taskRwd(callback,id,cids)
    self:sendReq("active.fsjnl.task",{id=id,cids=cids},callback)
end

-- 活动 仿生聚能炉 排行榜
function socketHelper:fsjnl_rank(callback)
    self:sendReq("active.fsjnl.getrank",{},callback)
end

-- 活动 仿生聚能炉 排行榜奖励
function socketHelper:fsjnl_rankRwd(callback,rank)
    self:sendReq("active.fsjnl.rankreward",{rank=rank},callback)
end


-- 活动 仿生聚能炉 领取充值奖励
function socketHelper:fsjnl_rechargeRwd(callback)
    self:sendReq("active.fsjnl.reward",{},callback)
end
--------------------------------------舰队编制start------------------------------------------

--舰队编制 get
function socketHelper:shipFormation_get(callback)
    self:sendReq("shipFormation.opt.get",{},callback)
end

--替换宝石
function socketHelper:shipFormation_replace(lid,planid,tid1,tid2,callback)
    self:sendReq("shipFormation.opt.replace",{lid = lid,planid = planid,tid1 = tid1,tid2 = tid2},callback)
end

--镶嵌宝石
function socketHelper:shipFormation_operation(lid,planid,tid,gid,callback)
    self:sendReq("shipFormation.opt.operation",{lid = lid,planid = planid,tid = tid,gid = gid},callback)
end

--使用推荐阵型
function socketHelper:shipFormation_useformation(lid,planid,rtid,callback)
    self:sendReq("shipFormation.opt.useformation",{lid = lid,planid = planid,rtid = rtid},callback)
end

--重置方案点位 
function socketHelper:shipFormation_reset(lid,planid,callback)
    self:sendReq("shipFormation.opt.reset",{lid = lid,planid = planid},callback)
end

--购买方案
function socketHelper:shipFormation_buyplan(lid,callback)
    self:sendReq("shipFormation.opt.buyplan",{lid = lid},callback)
end

--激活方案
function socketHelper:shipFormation_activplan(lid,planid,callback)
    self:sendReq("shipFormation.opt.activplan",{lid = lid,planid = planid},callback)
end

--激活阵型点
function socketHelper:shipFormation_activate(lid,planid,tid,callback)
    self:sendReq("shipFormation.opt.activate",{lid = lid,planid = planid,tid = tid},callback)
end

--分解宝石
function socketHelper:shipFormation_resolve(gid,callback)
    self:sendReq("shipFormation.opt.resolve",{gid = gid},callback)
end

--部署会议
function socketHelper:shipFormation_produce(gid,opt,callback)
    self:sendReq("shipFormation.opt.produce",{gid = gid,opt = opt},callback)
end

--拼图合成宝石
function socketHelper:shipFormation_merge(gfid,gmid,callback)
    self:sendReq("shipFormation.opt.merge",{gfid1 = gfid,gmid = gmid},callback)
end

--刷新宝石拼图碎片
function socketHelper:shipFormation_refreshgm(gmid,callback)
    self:sendReq("shipFormation.opt.refreshgm",{gmid = gmid},callback)
end

--商店购买
function socketHelper:shipFormation_buy(sid,num,callback)
    self:sendReq("shipFormation.opt.buy",{sid = sid,num = num},callback)
end

--直购领奖
function socketHelper:shipFormation_receivegift(gid,callback)
    self:sendReq("shipFormation.opt.receivegift",{gid = gid},callback)
end

--------------------------------------舰队编制end------------------------------------------

--深海挖掘排行榜
function socketHelper:shwj_getrank(callback)
    self:sendReq("active.shwj.getrank",{},callback)
end

--深海挖掘钻石购买礼包
function socketHelper:shwj_buy(idx,callback)
    self:sendReq("active.shwj.buy",{idx = idx},callback)
end

--深海挖掘领取直购礼包
function socketHelper:shwj_zgreward(idx,callback)
    self:sendReq("active.shwj.zgreward",{idx = idx},callback)
end

--深海挖掘排行榜领奖
function socketHelper:shwj_recerank(callback)
    self:sendReq("active.shwj.recerank",{},callback)
end

--深海挖掘任务奖励
function socketHelper:shwj_receive(task, tid, callback)
    self:sendReq("active.shwj.receive",{task = task, tid = tid},callback)
end


-- 活动 战备补给 领取充值奖励
function socketHelper:czsxy_receive(callback)
    self:sendReq("active.czsxy.receive",{},callback)
end

--机甲守卫 刷新
function socketHelper:jjsw_get(callback)
    self:sendReq("active.jjsw.get",{},callback)
end

--机甲守卫 设置守卫机甲
function socketHelper:jjsw_setm(mid, idx, callback)
    self:sendReq("active.jjsw.setm",{mid = mid, idx = idx},callback)
end

-- 机甲守卫 领取任务奖励
function socketHelper:jjsw_reward(idx1, idx2, num, callback)
    self:sendReq("active.jjsw.reward",{idx1 = idx1, idx2 = idx2, num = num},callback)
end

--机甲守卫 购买
function socketHelper:jjsw_buy(idx, num, callback)
    self:sendReq("active.jjsw.buy",{idx=idx, num=num},callback)
end

-- 玩法 佣兵挑战 数据初始化
function socketHelper:ybtz_init(callback)
    self:sendReq("ybtz.start.get",{},callback)
end

-- 玩法 佣兵挑战 选择小怪难度
function socketHelper:ybtz_check(grade, callback)
    self:sendReq("ybtz.start.check", {grade=grade}, callback)
end

-- 玩法 佣兵挑战 刷新小怪
function socketHelper:ybtz_refresh(callback)
    self:sendReq("ybtz.start.refresh",{},callback)
end

-- 玩法 佣兵挑战 成员进攻小怪进攻信息
function socketHelper:ybtz_members(callback)
    self:sendReq("ybtz.start.getmembers",{},callback)
end

-- 玩法 佣兵挑战 发布求助信息 || 承接别人的小怪
function socketHelper:ybtz_help(flag, callback)
    self:sendReq("ybtz.start.sethelp",{stats=flag},callback)
end

-- 玩法 佣兵挑战 小怪帮助信息
function socketHelper:ybtz_monsterInfo(oid, callback)
    self:sendReq("ybtz.start.gethelp",{uid=oid},callback)
end

-- 玩法 佣兵挑战 领小怪进攻奖励
function socketHelper:ybtz_monsterReward(mid, callback)
    self:sendReq("ybtz.start.reward",{id=mid},callback)
end

-- 玩法 佣兵挑战 召唤boss
function socketHelper:ybtz_callBoss(bid, callback)
    self:sendReq("ybtz.start.callboss",{},callback)
end

-- 玩法 佣兵挑战 boss奖励获得信息
function socketHelper:ybtz_bossRewardInfo(bGrade, callback)
    self:sendReq("ybtz.start.getbrlist",{bid=bGrade},callback)
end

-- 玩法 佣兵挑战 购买体力
function socketHelper:ybtz_buyEnergy(callback)
    self:sendReq("ybtz.start.buyenergy",{},callback)
end

-- 玩法 佣兵挑战 发起集结
function socketHelper:ybtzGatherCreate(callback,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    local troopsTb={targetid=targetid,tidx=tidx,idx=idx,fleetinfo=fleet,hero=hero,equip=equip,plane=plane,sequipSkill=equipSkill,at=aiTroop,heroList=heroList}
    troopsTb=GF_reqAddTroops(troopsTb, G_FIGHT_TYPE_armyGather)
    self:sendReq("ybtz.start.gather",troopsTb,callback)
end

-- 玩法 佣兵挑战 队长解散
function socketHelper:ybtz_dissolve(callback)
    self:sendReq("ybtz.start.dissolve",{},callback)
end

-- 玩法 佣兵挑战 集结详细
function socketHelper:ybtz_detail(callback,guid)
    self:sendReq("ybtz.start.detail",{guid=guid},callback)
end

-- 玩法 佣兵挑战 队长踢人
function socketHelper:ybtz_remove(callback,mid)
    self:sendReq("ybtz.start.remove",{mid=mid},callback)
end

-- 玩法 佣兵挑战 队员退出
function socketHelper:ybtz_quit(callback,guid)
    self:sendReq("ybtz.start.quit",{guid=guid},callback)
end

-- 玩法 佣兵挑战 集结加速
function socketHelper:ybtz_speed(callback,usegem)
    self:sendReq("ybtz.start.speed",{usegem=usegem},callback)
end

-- 玩法 佣兵挑战 全军团的集结队列
function socketHelper:ybtz_getqueues(callback)
    self:sendReq("ybtz.start.getqueues",{},callback)
end

-- 玩法 佣兵挑战 集结列表
function socketHelper:ybtz_gatherlist(callback)
    self:sendReq("ybtz.start.gatherlist",{},callback)
end

-- 活动 军令编译 商店购买道具
function socketHelper:jlby_shop(idx,callback)
    self:sendReq("active.jlby.shop",{idx=idx},callback)
end

-- 军令编译 获得充值奖励
function socketHelper:jlby_reward(num,callback)
    self:sendReq("active.jlby.reward",{num=num},callback)
end

-- 活动 军令编译 抽奖历史
function socketHelper:jlby_log(callback)
    self:sendReq("active.jlby.log",{},callback)
end

-- 活动 军令编译 抽奖
function socketHelper:jlby_lottery(num,callback)
    self:sendReq("active.jlby.lottery",{num=num},callback)
end

-- 活动 军令编译 刷新商店列表
function socketHelper:jlby_refreshS(callback)
    self:sendReq("active.jlby.refreshS",{},callback)
end

-- 活动 军令编译 get
function socketHelper:jlby_get(callback)
    self:sendReq("active.jlby.get",{},callback)
end

-- 装备大师 进化升级
function socketHelper:seMasterUp_level(callback,mid,idx)
    self:sendReq("sequip.master.masterUp",{mid = mid, idx = idx},callback)
end

-- 装备大师 进化科技 学习
function socketHelper:seMasterUp_techStudy(callback,mid,tid)
    self:sendReq("sequip.master.techUp",{mid = mid, tid = tid},callback)
end

-- 活动 进化骰子 初始化
function socketHelper:acJhsz_init(callback)
    self:sendReq("active.jhsz.get",{},callback)
end

-- 活动 进化骰子 抽奖
function socketHelper:acJhsz_lottery(callback,num,gem,free)
    self:sendReq("active.jhsz.roll",{num=num,gem=gem,free=free},callback)
end

-- 活动 进化骰子 领取充值奖励
function socketHelper:acJhsz_rechargeRwd(callback)
    self:sendReq("active.jhsz.receive",{},callback)
end

-- 活动 进化骰子 排行榜数据
function socketHelper:acJhsz_getRank(callback)
    self:sendReq("active.jhsz.getrank",{},callback)
end

-- 活动 进化骰子 排行榜领奖
function socketHelper:acJhsz_rankRwd(callback)
    self:sendReq("active.jhsz.recerank",{},callback)
end

-- 活动 进化骰子 兑换商品
function socketHelper:acJhsz_exchange(callback,num,idx1,idx2,sid)
    self:sendReq("active.jhsz.shop",{num=num,idx1=idx1,idx2=idx2,sid=sid},callback)
end


-- 活动 礼花工坊 领小工坊生产奖励
function socketHelper:lhgf_collect(fIdx, callback)
    self:sendReq("active.lhgf.collect",{id=fIdx},callback)
end

-- 活动 礼花工坊 领大工坊等级奖励
function socketHelper:lhgf_lvReward(mainLv, rType, callback)
    self:sendReq("active.lhgf.advreward",{ids=mainLv, method=rType},callback)
end

-- 活动 礼花工坊 一键领取大工坊等级奖励
function socketHelper:lhgf_lvRewardBatch(ids, callback)
    self:sendReq("active.lhgf.advrewardall",{ids=ids},callback)
end

-- 活动 礼花工坊 升级大工坊
function socketHelper:lhgf_upMain(callback)
    self:sendReq("active.lhgf.advanced",{},callback)
end

-- 活动 礼花工坊 升级小工坊
function socketHelper:lhgf_upSub(fIdx, time, callback)
    self:sendReq("active.lhgf.upgrade",{id=fIdx, num=time},callback)
end

-- 活动 礼花工坊 领取充值奖励
function socketHelper:lhgf_chargeReward(cid, callback)
    self:sendReq("active.lhgf.reward",{cid=cid},callback)
end

-- 活动 地心挖掘 抽奖
function socketHelper:dxwj_draw(free, num, callback)
    self:sendReq("active.dxwj.lottery",{num=num, free=free},callback)
end

-- 活动 地心挖掘 抽奖记录
function socketHelper:dxwj_drawLog(callback)
    self:sendReq("active.dxwj.getlog",{},callback)
end

-- 活动 地心挖掘 积分进度奖励
function socketHelper:dxwj_receive(rIdx, callback)
    self:sendReq("active.dxwj.receive",{rid=rIdx},callback)
end

-- 活动 地心挖掘 积分进度奖励
function socketHelper:dxwj_buy(isBuy, bxid, callback)
    self:sendReq("active.dxwj.buy",{bxid=bxid, isbuy=isBuy},callback)
end

-- 海湾商人 get
function socketHelper:acHwsr_get(callback)
    self:sendReq("active.hwsr.get", {}, callback)
end

-- 海湾商人 商店购买
function socketHelper:acHwsr_buy(id,callback)
    self:sendReq("active.hwsr.buy", {id = id}, callback)
end

-- 海湾商人 商店刷新
function socketHelper:acHwsr_refresh(fFlag,callback)
    self:sendReq("active.hwsr.refresh", {free = fFlag}, callback)
end

-- 海湾商人 任务奖励
function socketHelper:acHwsr_reward(id,num,callback)
    self:sendReq("active.hwsr.reward", {id = id,num = num}, callback)
end

-- 时间管理 选择加成
function socketHelper:acShgl_seltype(speedType,callback)
    self:sendReq("active.sjgl.choice", {speedType = speedType}, callback)
end

-- 时间管理 随机兑换
function socketHelper:acShgl_rConver(use,callback)
    self:sendReq("active.sjgl.rConver", {use = use}, callback)
end

-- 时间管理 固定兑换
function socketHelper:acShgl_aConver(idx,num,use,callback)
    self:sendReq("active.sjgl.aConver", {idx = idx,num = num,use = use}, callback)
end

-- 组件拓展 生产增幅器
function socketHelper:component_produceamp(sidx, callback)
    self:sendReq("component.set.produceamp",{slot=sidx},callback)
end

-- 组件拓展 拓展升星
function socketHelper:component_extgradestar(sidx, callback)
    self:sendReq("component.set.extgradestar",{slot=sidx},callback)
end

-- 组件拓展 拓展升级
function socketHelper:component_extupgrade(callback)
    self:sendReq("component.set.extupgrade",{},callback)
end

-- 组件拓展 增幅器切换
function socketHelper:component_changeamp(sidx, sid, aslot, callback)
    self:sendReq("component.set.changeamp",{slot=sidx, sid=sid, aslot=aslot},callback)
end

-- 组件拓展 生产道具兑换切换道具
function socketHelper:component_exchange(num, callback)
    self:sendReq("component.set.exchange",{num=num},callback)
end

-- 放大器共鸣抽奖 free=true 是免费抽奖 num =1. or 10.抽奖次数
function socketHelper:fdqgz_lottery(free, num, callback)
    self:sendReq("active.fdqgz.lottery",{free=free, num=num},callback)
end

-- 放大器共鸣抽奖日志
function socketHelper:fdqgz_getlog(callback)
    self:sendReq("active.fdqgz.getlog",{},callback)
end

-- 放大器共鸣 排行榜
function socketHelper:fdqgz_getrank(callback)
    self:sendReq("active.fdqgz.getrank",{},callback)
end

-- 放大器共鸣 购买抽奖道具
function socketHelper:fdqgz_buy(num, callback)
    self:sendReq("active.fdqgz.buy",{num=num},callback)
end

-- 放大器共鸣 排行榜奖励
function socketHelper:fdqgz_rankRwd(callback, rank)
    self:sendReq("active.fdqgz.rankreward",{rank=rank},callback)
end

-- 放大器共鸣 商店购买
function socketHelper:fdqgz_shopbuy(callback, id, num)
    self:sendReq("active.fdqgz.shopbuy",{id=id, num=num},callback)
end

-- 放大器共鸣 领取充值奖励
function socketHelper:fdqgz_reward(callback)
    self:sendReq("active.fdqgz.reward",{},callback)
end

-- 双12 领奖
function socketHelper:double12_reward(tid, id, callback)
    self:sendReq("active.double12.reward",{tid=tid, id=id},callback)
end

-- 芯片刮刮乐 get
function socketHelper:acXpggl_get(callback)
    self:sendReq("active.xpggl.get", {}, callback)
end

-- 芯片刮刮乐 选择套装
function socketHelper:acXpggl_selCore(sid,callback)
    self:sendReq("active.xpggl.check", {sid=sid}, callback)
end

-- 芯片刮刮乐 买道具
function socketHelper:acXpggl_buy(num,callback)
    self:sendReq("active.xpggl.buy", {num=num}, callback)
end

-- 芯片刮刮乐 刷新商店
function socketHelper:acXpggl_refresh(callback)
    self:sendReq("active.xpggl.refresh", {}, callback)
end

-- 芯片刮刮乐 刮奖
function socketHelper:acXpggl_shopbuy(id,callback)
    self:sendReq("active.xpggl.shopbuy", {id=id}, callback)
end

-- 芯片刮刮乐 进度奖励
function socketHelper:acXpggl_drawrew(id,cid,callback)
    self:sendReq("active.xpggl.drawrew", {id=id,cid=cid}, callback)
end

-- 贸易战 初始化
function socketHelper:tradeWar_init(callback)
    self:sendReq("tradeWar.opt.get",{},callback)
end

-- 贸易战 选择个人护航任务奖励模块
function socketHelper:tradeWar_pTradeSelectRwdType(callback,ctid)
    self:sendReq("tradeWar.opt.choiceTy",{ctid=ctid},callback)
end

-- 贸易战 刷新个人护航任务
function socketHelper:tradeWar_pTradeRefresh(callback,tradeid)
    self:sendReq("tradeWar.opt.refPerson",{tradeid=tradeid},callback)
end

-- 贸易战 购买抢夺次数
function socketHelper:tradeWar_buyRobNum(callback,gems)
    self:sendReq("tradeWar.opt.buyRobnum",{gems=gems},callback)
end

-- 贸易战 使用皮肤
function socketHelper:tradeWar_useSkin(callback,skinId)
    self:sendReq("tradeWar.opt.useskin",{skinId=skinId},callback)
end

-- 贸易战 发起个人护航任务
function socketHelper:tradeWar_pTradeCreate(callback,tb)
    tb = GF_reqAddTroops(tb, G_FIGHT_TYPE_tradeWar_pTrade1+tb.id-1)
    self:sendReq("tradeWar.opt.attack",tb,callback)
end

-- 贸易战 领取个人护航任务奖励
function socketHelper:tradeWar_pTradeReward(callback,tradeid)
    self:sendReq("tradeWar.opt.receivePer",{tradeid=tradeid},callback)
end

-- 贸易战 掠夺设置部队（个人护航）
function socketHelper:tradeWar_pRobSetTroop(callback,tb)
    tb = GF_reqAddTroops(tb, G_FIGHT_TYPE_tradeWar_pRob)
    self:sendReq("tradeWar.opt.setinfo",tb,callback)
end

-- 贸易战 刷新掠夺列表
function socketHelper:tradeWar_refreshRobList(callback,gems)
    self:sendReq("tradeWar.opt.refroblist",{gems=gems},callback)
end

-- 贸易战 获取军团成员数据
function socketHelper:tradeWar_getMemberList(callback)
    self:sendReq("tradeWar.opt.memberlist",{},callback)
end

-- 贸易战 指定列车长（发起军团护航）
function socketHelper:tradeWar_aTradeCreate(callback,trainuid)
    self:sendReq("tradeWar.opt.astart",{trainuid=trainuid},callback)
end

-- 贸易战 列车长选择军团护航奖励
function socketHelper:tradeWar_aTradeSelectRwd(callback,idx,rwid)
    self:sendReq("tradeWar.opt.choiceRw",{idx=idx,rwid=rwid},callback)
end

-- 贸易战 列车长设置部队(军团护航)
function socketHelper:tradeWar_aTradeSetTroop(callback,tb)
    tb = GF_reqAddTroops(tb, G_FIGHT_TYPE_tradeWar_aTrade1+tb.idx-1)
    self:sendReq("tradeWar.opt.asetinfo",tb,callback)
end

-- 贸易战 列车车厢报名
function socketHelper:tradeWar_aTradeSignUp(callback,idx)
    self:sendReq("tradeWar.opt.apply",{idx=idx},callback)
end

-- 贸易战 列车升级闪电列车
function socketHelper:tradeWar_aTradeUpgrade(callback,product_name)
    self:sendReq("tradeWar.opt.testCharge",{product_name=product_name},callback)
end

-- 贸易战 掠夺设置部队(军团护航)
function socketHelper:tradeWar_aRobSetTroop(callback,tb)
    tb = GF_reqAddTroops(tb, G_FIGHT_TYPE_tradeWar_aRob1+tb.idx-1)
    self:sendReq("tradeWar.opt.asetrobinfo",tb,callback)
end

-- 贸易战 抢夺之后，调用发奖接口
function socketHelper:tradeWar_robGotoReward(callback,targetId)
    self:sendReq("tradeWar.opt.getrobrw",{targetid=targetId},callback)
end

-- 贸易战 结束备车
function socketHelper:tradeWar_aTradePrepareOver(callback)
    self:sendReq("tradeWar.opt.endbc",{},callback)
end

----------------------- 联合利剑 ----------------------
function socketHelper:lhljBox_get(callback)
    self:sendReq("lhljBox.get",{},callback)
end

-- 宝藏打捞 刷新
function socketHelper:lhljBzdl_refresh(callback)
    self:sendReq("active.lhljBzdl.refresh",{},callback)
end

-- 宝藏打捞 拿奖
function socketHelper:lhljBzdl_getReward(i,callback)
    self:sendReq("active.lhljBzdl.getReward",{rKey=i},callback)
end

-- 芯片研发所 get
function socketHelper:acXpyfs_get(callback)
    self:sendReq("active.xpyfs.get", {}, callback)
end

-- 芯片研发所 购买商品
function socketHelper:acXpyfs_buy(sid, callback)
    self:sendReq("active.xpyfs.buy", {sid=sid}, callback)
end

-- 芯片研发所 刷新商店
function socketHelper:acXpyfs_refresh(callback)
    self:sendReq("active.xpyfs.refresh", {}, callback)
end

-- 芯片研发所 低级残渣兑换
function socketHelper:acXpyfs_exchange(num, callback)
    self:sendReq("active.xpyfs.exchange", {num=num}, callback)
end

-- 芯片研发所 领取任务奖励
function socketHelper:acXpyfs_receive(tid, callback)
    self:sendReq("active.xpyfs.receive", {tid=tid}, callback)
end

-- 芯片研发所 领取进度奖输出
function socketHelper:acXpyfs_rankreward(rid, callback)
    self:sendReq("active.xpyfs.rankreward", {rid=rid}, callback)
end

-- 异星转换器 抽奖
function socketHelper:yxzhq_draw(num, callback)
    self:sendReq("active.yxzhq.lottery", {num=num}, callback)
end

-- 异星转换器 抽奖记录
function socketHelper:yxzhq_drawLog(callback)
    self:sendReq("active.yxzhq.getlog", {}, callback)
end

-- 异星转换器 领直购奖励
function socketHelper:yxzhq_getZGReward(callback)
    self:sendReq("active.yxzhq.reward", {}, callback)
end

-- 异星转换器 指定转换
function socketHelper:yxzhq_collect(id, change, num, callback)
    self:sendReq("active.yxzhq.collect", {id=id, change=change, num=num}, callback)
end
--双12 测试充值
function socketHelper:double12_testCharge(product_name,callback)
    self:sendReq("active.double12.testCharge",{product_name=product_name},callback)
end
-- 活动 许愿池 get
function socketHelper:xyc_get(callback)
    self:sendReq("active.xyc.get", {}, callback)
end
-- 活动 许愿池 抽奖
function socketHelper:xyc_draw(num, callback)
    self:sendReq("active.xyc.lottery", {num=num}, callback)
end

-- 活动 许愿池 加入房间 rid 房间id
function socketHelper:xyc_join(rid, callback)
    self:sendReq("active.xyc.join", {rid=rid}, callback)
end

-- 活动 许愿池 购买抽奖道具
function socketHelper:xyc_buy(callback,num)
    self:sendReq("active.xyc.buy",{num=num},callback)
end

-- 活动 许愿池 抽奖记录
function socketHelper:xyc_drawLog(callback)
    self:sendReq("active.xyc.getLog", {}, callback)
end

-- 活动 许愿池 兑换代币
function socketHelper:xyc_exchange(callback)
    self:sendReq("active.xyc.exchange", {}, callback)
end

-- 活动 许愿池 请求房间数据  b -- 开始的 e 结束的
function socketHelper:xyc_roomInfo(b, e, callback)
    self:sendReq("active.xyc.getRoomInfo", {idx1=b, idx2=e}, callback)
end

-- 异星融合炉 领取任务奖励
function socketHelper:yxrhl_receive(callback)
    self:sendReq("active.yxrhl.receive",{},callback)
end

-- 异星融合炉 融合
function socketHelper:yxrhl_compose(use, useGem, num, chid, callback)
    self:sendReq("active.yxrhl.compose",{use=use, useGem=useGem, num=num, chid=chid},callback)
end

-- 活动通用充值测试接口
-- acKey 活动key
-- paramStr 活动充值参数
function socketHelper:acPay_test(acKey, paramStr, callback)
    self:sendReq("active.testCharge",{aname=acKey, idx=tostring(paramStr), product_name=tostring(paramStr)},callback)
end

-- 科技统筹 领奖
function socketHelper:plan_reward(id, tree, vip, callback)
    self:sendReq("alien.plan.reward", {id=id, tree=tree, vip=vip}, callback)
end

-- 战舰档案 刷新
function socketHelper:shipArc_get(callback)
    self:sendReq("zjda.get", {}, callback)
end

-- 战舰档案 档案升级
function socketHelper:shipArc_upArc(slot, callback)
    self:sendReq("shiparc.start.upgrade", {slot=slot}, callback)
end

-- 战舰档案 勋章升级
function socketHelper:shipArc_upMedal(slot, rid, callback)
    self:sendReq("shiparc.start.rupgrade", {slot=slot, rid=rid}, callback)
end

-- 战舰清理 抽奖
function socketHelper:zjql_draw(free, num, callback)
    self:sendReq("active.zjql.lottery", {free=free, num=num}, callback)
end

-- 战舰清理 抽奖记录
function socketHelper:zjql_drawLog(callback)
    self:sendReq("active.zjql.getlog", {}, callback)
end

-- 战舰清理 领进度奖励
function socketHelper:zjql_schReward(callback)
    self:sendReq("active.zjql.rawreward", {}, callback)
end

-- 战舰清理 领任务奖励
function socketHelper:zjql_taskReward(id, callback)
    self:sendReq("active.zjql.task", {id=id}, callback)
end
-- 活动通用充值测试接口
-- acKey 活动key
-- paramStr 活动充值参数
function socketHelper:acPay_test(acKey, paramStr, callback)
    self:sendReq("active.testCharge",{aname=acKey, idx=tostring(paramStr), product_name=tostring(paramStr)},callback)
end

--浪漫战舰 特权奖励
function socketHelper:lmzj_reward(callback)
    self:sendReq("active.lmzj.reward",{},callback)
end

--浪漫战舰 解锁关卡
function socketHelper:lmzj_unlock(callback)
    self:sendReq("active.lmzj.unlock",{},callback)
end

--浪漫战舰 购买船位
function socketHelper:lmzj_buyslot(bid,callback)
    self:sendReq("active.lmzj.buyslot",{bid=bid},callback)
end

--浪漫战舰 开始游戏 fleet=每种颜色的船出现的个数 [0,0,12,88] --所有的颜色的都要带过来。后没有就不0前面不出现的颜色要0占位。
function socketHelper:lmzj_start(bid,fleet,callback)
    self:sendReq("active.lmzj.start",{bid=bid, fleet=fleet},callback)
end

--浪漫战舰 购买道具
function socketHelper:lmzj_buy(id,num,callback)
    self:sendReq("active.lmzj.buy",{id=id, num=num},callback)
end

--浪漫战舰 使用道具
function socketHelper:lmzj_use(id,callback)
    self:sendReq("active.lmzj.use",{id=id},callback)
end

--浪漫战舰 船撤退
function socketHelper:lmzj_addship(ckey, point, callback)
    self:sendReq("active.lmzj.addship",{ckey=ckey, point=point},callback)
end

--浪漫战舰 进度奖励
function socketHelper:lmzj_gressreward(id,callback)
    self:sendReq("active.lmzj.gressreward",{id=id},callback)
end

--浪漫战舰 任务奖励 id":1,"tid":3,"vip":1   tid是大任务类型key  id是里面小的key,vip字段有值就是包含特权 没有特权不用传vip字段
function socketHelper:lmzj_taskreward(tid, id, vip, callback)
    self:sendReq("active.lmzj.taskreward",{id=id, tid=tid, vip=vip},callback)
end

function socketHelper:lmzj_saveData(data, callback)
    self:sendReq("active.lmzj.gamesave",{data=data},callback)
end

function socketHelper:lmzj_getData(callback)
    self:sendReq("active.lmzj.getgame",{},callback)
end

function socketHelper:lmzj_refresh(callback)
    self:sendReq("active.lmzj.refresh",{},callback)
end

-- 间谍系统 数据初始化
function socketHelper:spy_init(callback)
    self:sendReq("spyInquiry.opt.get",{},callback)
end

-- 间谍系统 审问间谍
function socketHelper:spy_trial(spyidx, callback)
    self:sendReq("spyInquiry.opt.trial",{spyidx=spyidx},callback)
end

-- 间谍系统 间谍答题
function socketHelper:spy_answer(callback, spyidx, qid, chid)
    self:sendReq("spyInquiry.opt.answer",{spyidx=spyidx,qid=qid,chid=chid},callback)
end

-- 间谍系统 收编间谍
function socketHelper:spy_collec(callback, spyidx)
    self:sendReq("spyInquiry.opt.collec",{spyidx=spyidx},callback)
end

-- 间谍系统 升级、突破间谍
function socketHelper:spy_upLv(spyIdx, callback)
    self:sendReq("spyInquiry.opt.lvup",{spyidx=spyIdx},callback)
end

-- 间谍系统 洗练属性 spyIdx 间谍下标 x 洗练类型
function socketHelper:spy_refine(spyIdx, x, callback)
    self:sendReq("spyInquiry.opt.succinct",{spyidx=spyIdx, x=x},callback)
end

-- 间谍系统 保存洗练
function socketHelper:spy_refineSave(spyIdx, callback)
    self:sendReq("spyInquiry.opt.upsuccinct",{spyidx=spyIdx},callback)
end

-- 间谍系统 自动洗练
function socketHelper:spy_refineAuto(spyIdx, x, callback)
    self:sendReq("spyInquiry.opt.autox",{spyidx=spyIdx, x=x},callback)
end

-- 间谍系统 开始抓捕间谍
function socketHelper:spy_arrestStart(cb,spyIdx)
    self:sendReq("spyInquiry.opt.arrest",{spyidx=spyIdx},cb)
end

-- 间谍系统 抓捕间谍
function socketHelper:spy_arrestOk(cb,spyIdx)
    self:sendReq("spyInquiry.opt.capture",{spyidx=spyIdx},cb)
end

-- 间谍系统 派遣间谍做任务
function socketHelper:spy_sendSpy(cb,idx,spys)
    self:sendReq("spyInquiry.opt.sendSpy",{idx=idx,spys=spys},cb)
end

-- 间谍系统 领取任务奖励
function socketHelper:spy_receive(cb,idx)
    self:sendReq("spyInquiry.opt.receive",{idx=idx},cb)
end

-- 间谍系统 分享联盟宝箱
function socketHelper:spy_share(cb,idx)
    self:sendReq("spyInquiry.opt.share",{idx=idx},cb)
end

-- 间谍系统 获取联盟分享的宝箱列表
function socketHelper:spy_getUnionBox(cb)
    self:sendReq("spyInquiry.opt.getunionBox",{},cb)
end

-- 间谍系统 领取联盟宝箱
function socketHelper:spy_receiveBox(cb,ruid,et,idx)
    self:sendReq("spyInquiry.opt.receiveBox",{ruid=ruid,et=et,idx=idx},cb)
end

-- 间谍系统 联盟宝箱领取日志
function socketHelper:spy_receiveLog(cb,ruid,et,aid,idx)
    self:sendReq("spyInquiry.opt.receiveLog",{ruid=ruid,et=et,aid=aid,idx=idx},cb)
end

-- 间谍系统 使用技能
function socketHelper:spy_useSkill(cb,sid)
    self:sendReq("spyInquiry.opt.useskill",{sid=sid},cb)
end
--船坞助手 抽奖
function socketHelper:cwzs_lottery(num,callback)
    self:sendReq("active.cwzs.lottery",{num = num},callback)
end

--船坞助手 日志
function socketHelper:cwzs_getlog(callback)
    self:sendReq("active.cwzs.getlog",{},callback)
end

--船坞助手 任务奖励
function socketHelper:cwzs_receive(ttype,tid,callback)
    self:sendReq("active.cwzs.receive",{ttype = ttype,tid = tid},callback)
end

--情报破译获奖日志
function socketHelper:qbqq_getlog(callback)
    self:sendReq("active.qbqq.getlog",{},callback)
end

--领取排行榜奖励
function socketHelper:qbqq_rankreward(callback)
    self:sendReq("active.qbqq.rankreward",{},callback)
end

--情报窃取排行榜
function socketHelper:qbqq_getrank(callback)
    self:sendReq("active.qbqq.getrank",{},callback)
end

--自动破译
function socketHelper:qbqq_auto(callback)
    self:sendReq("active.qbqq.auto",{},callback)
end

--破译情报
function socketHelper:qbqq_decipher(idx,callback)
    self:sendReq("active.qbqq.decipher",{idx = idx},callback)
end

--手动窃取
function socketHelper:qbqq_sdstart(callback)
    self:sendReq("active.qbqq.sdstart",{},callback)
end

--领取情报窃取任务奖励
function socketHelper:qbqq_receive(tid,callback)
    self:sendReq("active.qbqq.receive",{tid = tid},callback)
end

--情报窃取购买道具
function socketHelper:qbqq_buy(num,callback)
    self:sendReq("active.qbqq.buy",{num = num},callback)
end

-- 挂机玩法 刷新
function socketHelper:tankAdv_refresh(callback)
    self:sendReq("onhook.get.sx",{},callback)
end

-- 挂机玩法 升级玩家属性
function socketHelper:tankAdv_upgradeP(pIdx,level,callback)
    self:sendReq("onhook.get.uprole",{t=pIdx,n=level},callback)
end

-- 挂机玩法 波次结束结算奖励
-- t	int	(0主线，1副本一，2副本二)
-- s	int	关卡下标位置
-- m	int	消灭敌人数量
-- c	int	是否通过1通过，0失败
-- n	int	扫荡次数 主线任务正常通过为0
-- b	int	波次
function socketHelper:tankAdv_waveFinished(t,s,m,c,n,b,callback)
    self:sendReq("onhook.get.pass",{t=t,s=s,m=m,c=c,n=n,b=b},callback)
end

-- 挂机玩法 抽取装备 技能 宠物
--t	int	1装备池，2技能池，3宠物池
--s	int	抽取数量下边
--c	int	钻石消耗数量
--抽取技能时，返回的是技能配置的id字段而非下标，需要注意。
function socketHelper:tankAdv_lottery(t,s,c,callback)
    self:sendReq("onhook.get.take",{t=t,s=s,cost=c},callback)
end

-- 挂机玩法 升级装备 技能 宠物
-- t	int	类型1装备，2技能，3宠物
-- s	int	道具id
-- c	int	(0单个装备升级，1批量升级)
function socketHelper:tankAdv_upgrade(t,s,c,callback)
    self:sendReq("onhook.get.upgrade",{t=t,s=s,c=c},callback)
end

-- 挂机玩法 装备装备 技能 宠物
-- t	int	1装备，2技能，3宠物
-- s	int	道具id 传0卸下
-- y	int	位置
function socketHelper:tankAdv_set(t,s,y,callback)
    self:sendReq("onhook.get.equip",{t=t,s=s,y=y},callback)
end

-- 挂机玩法 刷新特性
-- t	table	抽取的位置
function socketHelper:tankAdv_refreshTX(t,callback)
    self:sendReq("onhook.get.taketx",{t=t},callback)
end

-- 挂机玩法 领取任务奖励
-- t	int	1每日任务 2主线任务 3赛季任务
-- s	int	任务下标
function socketHelper:tankAdv_getTaskReward(t,s,callback)
    self:sendReq("onhook.get.draw",{t=t,s=s},callback)
end

-- 挂机玩法 国外金币直购
-- t	int	礼包id
function socketHelper:tankAdv_buy(t,callback)
    self:sendReq("onhook.get.buygift",{t=t},callback)
end

-- 挂机玩法 领取月卡奖励
function socketHelper:tankAdv_getSPReward(callback)
    self:sendReq("onhook.get.drawmoon",{},callback)
end

-- 挂机玩法 领取离线奖励
function socketHelper:tankAdv_getOffReward(callback)
    self:sendReq("onhook.get.offdraw",{},callback)
end

-- 挂机玩法 战令奖励
function socketHelper:tankAdv_getZLReward(callback)
    self:sendReq("onhook.get.reward",{},callback)
end

-- 挂机玩法 排行榜数据
function socketHelper:tankAdv_getRank(callback)
    self:sendReq("onhook.get.getrank",{},callback)
end

-- 挂机玩法 排行榜领奖
function socketHelper:tankAdv_getRankReward(yrank, callback)
    self:sendReq("onhook.get.rankreward",{rank=yrank},callback)
end

-- 挂机玩法 刷新排行榜
function socketHelper:tankAdv_setRank(callback)
    self:sendReq("onhook.get.setrank",{},callback)
end

-- 沙滩小店活动 刷新
function socketHelper:stxd_refresh(callback)
    self:sendReq("active.stxd.refresh",{},callback)
end

-- 沙滩小店活动 领取贝壳奖励
function socketHelper:stxd_getCoin(callback)
    self:sendReq("active.stxd.cleanbk", {}, callback)
end

-- 沙滩小店活动 代币log
function socketHelper:stxd_log(callback)
    self:sendReq("active.stxd.getbk",{},callback)
end

-- 沙滩小店活动 根据分享码获取某个玩家的杂货铺数据
function socketHelper:stxd_shopInfo(shareCode, callback)
    self:sendReq("active.stxd.getstxd",{code=shareCode},callback)
end

-- 沙滩小店活动 刷新自己的商店 gem -- 刷新需要的钻石数量
function socketHelper:stxd_refreshShop(gem, callback)
    self:sendReq("active.stxd.refshop",{gem=gem},callback)
end

-- 沙滩小店活动 出售零件
function socketHelper:stxd_sellProp(num, price, code, callback)
    self:sendReq("active.stxd.sell",{num=num, price=price, code=code},callback)
end

-- 沙滩小店活动 领任务奖励
function socketHelper:stxd_task(tIndex, callback)
    self:sendReq("active.stxd.trwd",{idx=tIndex},callback)
end

-- 沙滩小店活动 代币兑换
function socketHelper:stxd_exchange(gid, num, idx, callback)
    self:sendReq("active.stxd.exchange",{tidx=gid, num=num, idx=idx},callback)
end

-- 王者之争 3v3 荣誉对决 初始化
function socketHelper:trioWar_get(callback)
    self:sendReq("triowar.opt.get",{},callback)
end

-- 王者之争 3v3 荣誉对决 设置部队
function socketHelper:trioWar_setTroop(callback,tb)
    tb = GF_reqAddTroops(tb, G_FIGHT_TYPE_trioWar1+tb.idx-1)
    self:sendReq("triowar.opt.settroops",tb,callback)
end

-- 王者之争 3v3 荣誉对决 刷新挑战列表
function socketHelper:trioWar_refreshBattleList(callback)
    self:sendReq("triowar.opt.refreshlist",{},callback)
end

-- 王者之争 3v3 荣誉对决 领取排名奖励
function socketHelper:trioWar_rankReward(callback,stage,day,rank)
    self:sendReq("triowar.opt.rankReward",{stage=stage,day=day,rank=rank},callback)
end

-- 王者之争 3v3 荣誉对决 商店购买
function socketHelper:trioWar_ShopBuy(callback,idx,num)
    self:sendReq("triowar.opt.buy",{idx=idx,num=num},callback)
end

-- 登录送将领累计签到奖励
function socketHelper:dlsjl_reward(idx,callback)
    self:sendReq("active.dlsjl.reward",{idx = idx},callback)
end

-- 登录送将领累计签到补签
function socketHelper:dlsjl_recheck(callback)
    self:sendReq("active.dlsjl.recheck",{},callback)
end

-- 登录送将领累计签到
function socketHelper:dlsjl_sign(callback)
    self:sendReq("active.dlsjl.sign",{},callback)
end

-- 老兵打靶 get
function socketHelper:lbdb_get(callback)
    self:sendReq("active.lbdb.get",{},callback)
end

-- 老兵打靶 选择大奖
function socketHelper:lbdb_choose(cid,callback)
    self:sendReq("active.lbdb.choose",{cid=cid},callback)
end

-- 老兵打靶 抽奖
function socketHelper:lbdb_lottery(num,callback)
    self:sendReq("active.lbdb.lottery",{num=num},callback)
end

-- 老兵打靶 商店
function socketHelper:lbdb_shop(idx,num,callback)
    self:sendReq("active.lbdb.shop",{idx=idx, num=num},callback)
end

-- 老兵打靶 排行榜
function socketHelper:lbdb_getrank(callback)
    self:sendReq("active.lbdb.getrank",{},callback)
end

-- 老兵打靶 领取排行榜奖励
function socketHelper:lbdb_recerank(callback)
    self:sendReq("active.lbdb.recerank",{},callback)
end

-- 老兵打靶 抽奖记录
function socketHelper:lbdb_log(callback)
    self:sendReq("active.lbdb.log",{},callback)
end

-- vip点抽奖
function socketHelper:svip_draw(num, callback)
    self:sendReq("user.suprvip.draw",{num=num},callback)
end

-- 负熵 数据刷新
function socketHelper:entropy_get(callback)
    self:sendReq("entropy.start.get",{},callback)
end

-- 负熵 节点升级
function socketHelper:entropy_upLv(callback, index, level)
    self:sendReq("entropy.start.level",{index=index, level=level},callback)
end

-- 擦拭神像 初始化
function socketHelper:cssx_get(callback)
    self:sendReq("active.cssx.get",{},callback)
end

-- 擦拭神像 刷新雕像
function socketHelper:cssx_refreshRole(callback)
    self:sendReq("active.cssx.refSx",{},callback)
end

-- 擦拭神像 抽奖
function socketHelper:cssx_lottery(callback,all,free)
    self:sendReq("active.cssx.lottery",{all=all,free=free},callback)
end

-- 擦拭神像 任务领奖
function socketHelper:cssx_receiveTask(callback,tid)
    self:sendReq("active.cssx.receive",{tid=tid},callback)
end

-- 擦拭神像 抽奖日志
function socketHelper:cssx_lotteryLog(callback)
    self:sendReq("active.cssx.getlog",{},callback)
end

--密码破译 初始化
function socketHelper:mmpy_get(callback)
    self:sendReq("active.mmpy.get",{},callback)
end

--密码破译 抽奖
function socketHelper:mmpy_draw(num, callback)
    self:sendReq("active.mmpy.draw",{num=num},callback)
end

--密码破译 抽奖日志
function socketHelper:mmpy_getlog(callback)
    self:sendReq("active.mmpy.getlog",{},callback)
end

--密码破译 排名奖励
function socketHelper:mmpy_rankreward(rank,callback)
    self:sendReq("active.mmpy.rankreward",{rank=rank},callback)
end

--密码破译 排行榜
function socketHelper:mmpy_getrank(callback)
    self:sendReq("active.mmpy.getrank",{},callback)
end

--密码破译 任务奖励
function socketHelper:mmpy_task(id,num,callback)
    self:sendReq("active.mmpy.task",{id=id,num=num},callback)
end

--密码破译 购买特权
function socketHelper:mmpy_buygift(dw,callback)
    self:sendReq("active.mmpy.buygift",{dw = dw},callback)
end

--密码破译 领取特权奖励
function socketHelper:mmpy_reward(callback)
    self:sendReq("active.mmpy.reward",{},callback)
end

--密码破译 购买道具
function socketHelper:mmpy_buy(num,callback)
    self:sendReq("active.mmpy.buy",{num=num},callback)
end

--------------------------------------海神雕像start------------------------------------------

function socketHelper:poseidon_get(callback)
    self:sendReq("poseidon.start.get",{},callback)
end

--使用主动技能
function socketHelper:poseidon_useskill(index,callback)
    self:sendReq("poseidon.start.useskill",{index = index},callback)
end

--进阶
function socketHelper:poseidon_advance(index,callback)
    self:sendReq("poseidon.start.advance",{index = index},callback)
end

--升级
function socketHelper:poseidon_upgrade(num,index,callback)
    self:sendReq("poseidon.start.upgrade",{num = num,index = index},callback)
end

--抽奖 use等于true就是使用道具 否则使用钻石。
function socketHelper:poseidon_lottery(num,use,callback)
    self:sendReq("poseidon.start.lottery",{num = num,use = use},callback)
end

--进度奖励
function socketHelper:poseidon_reward(num,callback)
    self:sendReq("poseidon.start.reward",{num = num},callback)
end
--------------------------------------海神雕像end--------------------------------------------


-- 活动幸运密码 初始化
function socketHelper:acXymm_get(callback)
    self:sendReq("active.xymm.get",{},callback)
end

-- 活动幸运密码 抽奖
function socketHelper:acXymm_lottery(callback,i)
    self:sendReq("active.xymm.lottery",{i=i},callback)
end

-- 活动幸运密码 刷新所有牌
function socketHelper:acXymm_refresh(callback)
    self:sendReq("active.xymm.refresh",{},callback)
end

-- 活动幸运密码 初始化
function socketHelper:acXymm_getLog(callback)
    self:sendReq("active.xymm.getlog",{},callback)
end

-- 夏日指针 刷新
function socketHelper:xrzz_refresh(callback)
    self:sendReq("active.xrzz.refresh",{},callback)  
end

-- 夏日指针 选择奖励
function socketHelper:xrzz_choose(idx, ridx, callback)
    self:sendReq("active.xrzz.choose",{idx=idx, ridx=ridx},callback)  
end

-- 夏日指针 抽奖
function socketHelper:xrzz_lottery(num, callback)
    self:sendReq("active.xrzz.lottery",{num=num},callback)  
end

-- 夏日指针 购买道具
function socketHelper:xrzz_buy(num, callback)
    self:sendReq("active.xrzz.buy",{num=num},callback)  
end

-- 夺海奇兵 购买挑战次数
function socketHelper:killRaceBuyBatttleTimes(callback)
    self:sendReq("killrace.killrace.buyattnum",{},callback)
end

-- 捍卫领空 格子初始化
function socketHelper:hwlk_get(callback)
    self:sendReq("active.hwlk.get",{},callback)
end
-- 捍卫领空 商店兑换
function socketHelper:hwlk_exchange(sid, num, callback)
    self:sendReq("active.hwlk.exchange",{sid=sid, num=num},callback)
end
-- 捍卫领空 购买道具
function socketHelper:hwlk_buy(num, callback)
    self:sendReq("active.hwlk.buy",{num=num},callback)
end
-- 捍卫领空 抽奖
function socketHelper:hwlk_lottery(free, num, callback)
    self:sendReq("active.hwlk.lottery",{free=free, num=num},callback)
end
-- 捍卫领空 领取奖励
function socketHelper:hwlk_receive(callback)
    self:sendReq("active.hwlk.receive",{},callback)
end
-- 捍卫领空 日志
function socketHelper:hwlk_getlog(callback)
    self:sendReq("active.hwlk.getlog",{},callback)
end
-- 捍卫领空 选择奖励
function socketHelper:hwlk_select(cid, callback)
    self:sendReq("active.hwlk.choice",{cid=cid},callback)
end

-- 飞鹰计划 初始化
function socketHelper:acFyjh_init(callback)
    self:sendReq("active.fyjh.get",{},callback)  
end

-- 飞鹰计划 排行榜
function socketHelper:acFyjh_rankList(callback)
    self:sendReq("active.fyjh.getrank",{},callback)  
end

-- 飞鹰计划 领取排名奖励
function socketHelper:acFyjh_rankReward(callback,rank)
    self:sendReq("active.fyjh.rankreward",{rank=rank},callback)  
end

-- 飞鹰计划 挖掘
function socketHelper:acFyjh_open(callback,idx,gid,gids)
    self:sendReq("active.fyjh.open",{idx=idx,gid=gid,gids=gids},callback)  
end

-- 飞鹰计划 检查收集物（防止前后端状态不一致，卡关卡）
function socketHelper:acFyjh_repair(callback,gid,gids)
    self:sendReq("active.fyjh.repair",{gid=gid,gids=gids},callback)  
end

-- 飞鹰计划 进入下一关
function socketHelper:acFyjh_enter(callback)
    self:sendReq("active.fyjh.enter",{},callback)  
end

-- 飞鹰计划 重置关卡状态（本地测试专用）
function socketHelper:acFyjh_test(callback,mid)
    self:sendReq("active.fyjh.test",{mid=mid},callback)  
end

-- 传送轨道 使用道具
function socketHelper:baseMove_set(callback,moveId)
    self:sendReq("basemove.opt.set",{moveId=moveId},callback)
end

-- 疯狂扭蛋选择奖励库
function socketHelper:fknd_checkpool(tid, gem, callback)
    self:sendReq("active.fknd.checkpool",{tid=tid, gem=gem},callback)
end

-- 疯狂扭蛋刷新倍率
function socketHelper:fknd_refrate(callback)
    self:sendReq("active.fknd.refrate",{},callback)
end

-- 疯狂扭蛋购买道具
function socketHelper:fknd_buy(num, callback)
    self:sendReq("active.fknd.buy",{num=num},callback)
end

-- 疯狂扭蛋抽奖
function socketHelper:fknd_lottery(slot,callback)
    self:sendReq("active.fknd.lottery",{slot=slot},callback)
end

-- 疯狂扭蛋抽奖日志
function socketHelper:fknd_getlog(callback)
    self:sendReq("active.fknd.getlog",{},callback)
end

-- 疯狂扭蛋开始
function socketHelper:fknd_begin(callback)
    self:sendReq("active.fknd.begin",{},callback)
end

-- 疯狂扭蛋进度奖励
function socketHelper:fknd_reward(tid, callback)
    self:sendReq("active.fknd.reward",{tid=tid},callback)
end

-- 疯狂扭蛋
function socketHelper:fknd_get(callback)
    self:sendReq("active.fknd.get",{},callback)
end

-- 伐木 数据同步
function socketHelper:fmhd_get(callback)
    self:sendReq("active.fmhd.get",{},callback)
end

-- 伐木 购买解锁道具
function socketHelper:fmhd_buy(num, callback)
    self:sendReq("active.fmhd.buy",{num=num},callback)
end

-- 伐木 解锁地块
function socketHelper:fmhd_unland(land, callback)
    self:sendReq("active.fmhd.unland",{land=land},callback)
end

-- 伐木 砍树
function socketHelper:fmhd_cuttree(land, tree, callback)
    self:sendReq("active.fmhd.cuttree",{land=land, tree=tree},callback)
end

-- 伐木 重置地块
function socketHelper:fmhd_retrees(tree, callback)
    self:sendReq("active.fmhd.retrees",{tree=tree},callback)
end

-- 伐木 搬运木头
function socketHelper:fmhd_carry(pid, num, callback)
    self:sendReq("active.fmhd.carry",{pid=pid, num=num},callback)
end

-- 伐木 添加斗轮机升级材料
function socketHelper:fmhd_addwood(callback)
    self:sendReq("active.fmhd.addwood",{},callback)
end

-- 伐木 伐木场转换原木
function socketHelper:fmhd_conver(callback)
    self:sendReq("active.fmhd.conver",{},callback)
end

-- 伐木 收取代币
function socketHelper:fmhd_collect(callback)
    self:sendReq("active.fmhd.collect",{},callback)
end

-- 伐木 收取日志
function socketHelper:fmhd_getlog(callback)
    self:sendReq("active.fmhd.getlog",{},callback)
end



--tradeWar.opt.usemskin
function socketHelper:tradeWar_usemskin(skinId,callback)
    self:sendReq("tradeWar.opt.usemskin",{skinId=skinId},callback)
end

-- 深海秘宝 初始化
function socketHelper:relicInit(callback)
    self:sendReq("relic.start.get",{},callback)
end

-- 深海秘宝 修复
function socketHelper:relicGradeUp(callback,pid,max)
    self:sendReq("relic.start.rupgrade",{pid=pid,max=max},callback)
end

-- 深海秘宝 保养
function socketHelper:relicLevelUp(callback,pid,max)
    self:sendReq("relic.start.upgrade",{pid=pid,max=max},callback)
end

-- 深海秘宝 展示
function socketHelper:relicDisplay(callback,pid)
    self:sendReq("relic.start.show",{pid=pid},callback)
end

-- 深海秘宝 旋涡探宝 刷新任务
function socketHelper:relicTaskRefresh(callback,id)
    self:sendReq("relic.start.reftask",{id=id},callback)
end

-- 深海秘宝 旋涡探宝 任务派遣
function socketHelper:relicTaskBegin(callback,id,hids)
    self:sendReq("relic.start.task",{id=id,hids=hids},callback)
end

-- 深海秘宝 旋涡探宝 一键派遣
function socketHelper:relicTaskOneKey(callback,ids,hids)
    self:sendReq("relic.start.alltask",{ids=ids,hids=hids},callback)
end

-- 深海秘宝 旋涡探宝 任务奖励(领取所有可领的)
function socketHelper:relicTaskReward(callback)
    self:sendReq("relic.start.taskreward",{},callback)
end

-- 深海秘宝 旋涡探宝 购买任务上限
function socketHelper:relicTaskBuyLimit(callback,num)
    self:sendReq("relic.start.buy",{num=num},callback)
end

-- 深海秘宝 旋涡探宝 进度宝箱奖励
function socketHelper:relicScheduleReward(callback)
    self:sendReq("relic.start.treward",{},callback)
end

-- 深海秘宝 旋涡探宝 月卡奖励
function socketHelper:relicMonthReward(callback)
    self:sendReq("relic.start.mreward",{},callback)
end

--cmd: active.jdgf.bpreward
function socketHelper:jdgf_bpreward(callback)
    self:sendReq("active.jdgf.bpreward",{},callback)
end

--cmd: active.jdgf.buybp
function socketHelper:jdgf_buybp(callback)
    self:sendReq("active.jdgf.buybp",{},callback)
end

--cmd: active.jdgf.levelreward
function socketHelper:jdgf_levelreward(callback)
    self:sendReq("active.jdgf.levelreward",{},callback)
end

--cmd: active.jdgf.buyct num
function socketHelper:jdgf_buyct(num,callback)
    self:sendReq("active.jdgf.buyct",{num=num},callback)
end

--cmd: active.jdgf.stageclear lv,clear 
function socketHelper:jdgf_stageclear(lv,clear,callback)
    self:sendReq("active.jdgf.stageclear",{lv=lv,clear=clear},callback)
end

--cmd: active.jdgf.enterlevel lv
function socketHelper:jdgf_enterlevel(lv,callback)
    self:sendReq("active.jdgf.enterlevel",{lv=lv},callback)
end

function socketHelper:jdgf_get(callback)
    self:sendReq("active.jdgf.get",{},callback)
end

function socketHelper:jdgf_test(callback)
    self:sendReq("active.jdgf.test",{},callback)
end

--cmd: active.jdgf.useitem lv 关卡ID  pid 道具ID
function socketHelper:jdgf_useitem(lv,pid,callback)
    self:sendReq("active.jdgf.useitem",{lv=lv,pid=pid},callback)
end

--cmd: active.jdgf.buyitem lv 关卡ID  pid 道具ID
function socketHelper:jdgf_buyitem(pid,num,callback)
    self:sendReq("active.jdgf.buyitem",{pid=pid,num=num},callback)
end

-- 秘密贸易
function socketHelper:mmmy_get(callback)
    self:sendReq("active.mmmy.get",{},callback)
end

-- 秘密贸易
function socketHelper:mmmy_send(idx,callback)
    self:sendReq("active.mmmy.send",{idx=idx},callback)
end

-- 秘密贸易
function socketHelper:mmmy_accelerate(idx,callback)
    self:sendReq("active.mmmy.accelerate",{idx=idx},callback)
end

-- 秘密贸易
function socketHelper:mmmy_takereward(idx,callback)
    self:sendReq("active.mmmy.takereward",{idx=idx},callback)
end

-- 秘密贸易
function socketHelper:mmmy_doauto(callback)
    self:sendReq("active.mmmy.doauto",{},callback)
end

-- 秘密贸易
function socketHelper:mmmy_unlockslot(idx,callback)
    self:sendReq("active.mmmy.unlockslot",{idx=idx},callback)
end

-- 秘密贸易
function socketHelper:mmmy_buysuprop(num,callback)
    self:sendReq("active.mmmy.buysuprop",{num=num},callback)
end

-- 秘密贸易
function socketHelper:mmmy_upgrade(pid,num,callback)
    self:sendReq("active.mmmy.upgrade",{pid=pid,num=num},callback)
end

-- 秘密贸易
function socketHelper:mmmy_openbox(pid,num,callback)
    self:sendReq("active.mmmy.openbox",{pid=pid,num=num},callback)
end

-- 秘密贸易
function socketHelper:mmmy_takepreward(callback)
    self:sendReq("active.mmmy.takepreward",{},callback)
end

-- 活动复活节探宝 领成就任务奖励
function socketHelper:qmngy_getTaskR(callback, taskType, idx)
    self:sendReq("active.qmngy.taskreward",{id=taskType, idx=idx},callback)
end

-- 活动复活节探宝 成就大奖
function socketHelper:qmngy_getAchiBigR(callback)
    self:sendReq("active.qmngy.bigreward",{},callback)
end

function socketHelper:map_newsearch(mtype,type,level,callback)
    self:sendReq("map.newsearch",{mtype=mtype,type=type,level=level},callback)
end

-- 海钓时光 任务领奖
function socketHelper:hdsg_taskRwd(callback)
    self:sendReq("active.hdsg.taskreward",{},callback)
end

-- 海钓时光 排行榜
function socketHelper:hdsg_rankList(callback)
    self:sendReq("active.hdsg.getrank",{},callback)
end

-- 海钓时光 排行榜领奖
function socketHelper:hdsg_rankReward(callback,rank)
    self:sendReq("active.hdsg.rankreward",{rank=rank},callback)
end

-- 海钓时光 钻石购买助力（战令）
function socketHelper:hdsg_helpBuy(callback)
    self:sendReq("active.hdsg.buyGvip",{},callback)
end

-- 海钓时光 助力领奖（战令）
function socketHelper:hdsg_helpRwd(callback)
    self:sendReq("active.hdsg.reward",{},callback)
end

-- 海钓时光 轮盘抽奖
function socketHelper:hdsg_lottery(callback,num)
    self:sendReq("active.hdsg.lottery",{num=num},callback)
end

-- 海钓时光 轮盘抽奖日志
function socketHelper:hdsg_lotteryLog(callback)
    self:sendReq("active.hdsg.getlog",{},callback)
end

-- 海钓时光 渔具保养
function socketHelper:hdsg_gearUpgrade(callback,eid,num)
    self:sendReq("active.hdsg.upgrade",{eid=eid,num=num},callback)
end

-- 海钓时光 购买关卡内道具
function socketHelper:hdsg_buyProp(callback,pid,num)
    self:sendReq("active.hdsg.buy",{pid=pid,num=num},callback)
end

-- 海钓时光 开始钓鱼
function socketHelper:hdsg_gameStart(callback,id,mul,pids)
    self:sendReq("active.hdsg.start",{id=id,mul=mul,pids=pids},callback)
end

-- 海钓时光 领取图鉴奖励
function socketHelper:hdsg_bookRwd(callback)
    self:sendReq("active.hdsg.breward",{},callback)
end

-- 海钓时光 钓鱼结算
function socketHelper:hdsg_gameOver(callback,i,ii)
    self:sendReq("active.hdsg.gameover",{i=i,ii=ii},callback)
end

-- 海钓时光 钓鱼结算
function socketHelper:hdsg_gameReward(callback,mcp)
    self:sendReq("active.hdsg.gamereward",{mcp=mcp},callback)
end

-- 海钓时光 钓鱼取消
function socketHelper:hdsg_gameCancel(callback)
    self:sendReq("active.hdsg.cancel",{},callback)
end

-- 海钓时光 初始化
function socketHelper:hdsg_get(callback)
    self:sendReq("active.hdsg.get",{},callback)
end

--cmd: active.bzld.claim
function socketHelper:bzld_claim(callback)
    self:sendReq("active.bzld.claim",{},callback)
end

--cmd: active.bzld.receive
function socketHelper:bzld_receive(double, callback)
    self:sendReq("active.bzld.receive",{double=double},callback)
end

--cmd: active.bzld.buy num
function socketHelper:bzld_buy(num,lvl, callback)
    self:sendReq("active.bzld.buy",{num=num,lvl=lvl},callback)
end

--cmd: active.bzld.getlog
function socketHelper:bzld_getlog(callback)
    self:sendReq("active.bzld.getlog",{},callback)
end

--cmd: active.bzld.lottery num
function socketHelper:bzld_lottery(num, callback)
    self:sendReq("active.bzld.lottery",{num=num},callback)
end

--cmd: active.bzld.zgbuy
function socketHelper:bzld_zgbuy(callback)
   self:sendReq("active.bzld.testCharge",{},callback)
end

function socketHelper:qxzz_get(callback)
    self:sendReq("active.qxzz.get",{},callback)
end

function socketHelper:qxzz_lottery(callback,type)
    self:sendReq("active.qxzz.lottery",{type=type},callback)
end

function socketHelper:qxzz_assemble(callback,idx)
    self:sendReq("active.qxzz.assemble",{idx=idx},callback)
end

function socketHelper:qxzz_getrank(callback)
    self:sendReq("active.qxzz.getrank",{},callback)
end

function socketHelper:qxzz_refwp(callback)
    self:sendReq("active.qxzz.refwp",{},callback)
end

function socketHelper:qxzz_recycle(callback,itb)
    self:sendReq("active.qxzz.recycle",{itb=itb},callback)
end

function socketHelper:qxzz_receive(callback)
    self:sendReq("active.qxzz.receive",{},callback)
end

function socketHelper:qxzz_log(callback)
    self:sendReq("active.qxzz.log",{},callback)
end

-- 战舰大冒险 购买挑战次数
function socketHelper:zjdmx_battle_buyenergy(num, gold, callback)
    self:sendReq("zjdmx.battle.buyenergy",{num=num, gold=gold},callback)
end

-- 战舰大冒险 开始打关卡
function socketHelper:zjdmx_battle_start(cid, callback)
    self:sendReq("zjdmx.battle.start",{cid=cid},callback)
end

-- 战舰大冒险 战力排行榜 
function socketHelper:zjdmx_battle_getrank(callback)
    self:sendReq("zjdmx.battle.getrank",{},callback)
end

-- 战舰大冒险 领取排名奖励
function socketHelper:zjdmx_battle_rankreward(rank, callback)
    self:sendReq("zjdmx.battle.rankreward",{rank=rank},callback)
end

-- 战舰大冒险 战斗结束
-- w=1 是通关的时候传的参数。
-- 如果没有打过不用传任何参数
function socketHelper:zjdmx_battle_over(w, callback)
    self:sendReq("zjdmx.battle.over",{w=w},callback)
end

-- 战舰大冒险 扫荡
function socketHelper:zjdmx_battle_raid(cid, callback)
    self:sendReq("zjdmx.battle.raid",{cid=cid},callback)
end


--cmd: active.qdjm.get
function socketHelper:qdjm_get(callback)
    self:sendReq("active.qdjm.get",{},callback)
end

--cmd: active.qdjm.resolve
function socketHelper:qdjm_resolve(idx,callback)
    self:sendReq("active.qdjm.resolve",{idx=idx},callback)
end

--cmd: active.qdjm.lottery type 抽奖类型 对应配置drawMult的索引 auto 是否自动抽奖直接出结果
function socketHelper:qdjm_lottery(type,auto,callback)
    self:sendReq("active.qdjm.lottery",{type=type,auto=auto},callback)
end

function socketHelper:qdjm_receive(double, callback)
    self:sendReq("active.qdjm.receive",{double=double},callback)
end

function socketHelper:qdjm_claim(callback)
    self:sendReq("active.qdjm.claim",{},callback)
end

function socketHelper:qdjm_getlog(callback)
    self:sendReq("active.qdjm.getlog",{},callback)
end

function socketHelper:qdjm_zgbuy(callback)
    self:sendReq("active.qdjm.testCharge",{},callback)
end

-- 秘密贸易
function socketHelper:qdjm_takepreward(callback)
    self:sendReq("active.qdjm.takepreward",{},callback)
end

-- 火炮行军 抽奖
function socketHelper:hpxj_lottery(callback,ctype,num)
    self:sendReq("active.hpxj.lottery",{ctype=ctype,num=num},callback)
end

-- 火炮行军 抽奖日志
function socketHelper:hpxj_log(callback)
    self:sendReq("active.hpxj.getlog",{},callback)
end

-- 火炮行军 领取任务奖励
function socketHelper:hpxj_taskRwd(callback)
    self:sendReq("active.hpxj.receive",{},callback)
end

-- 火炮行军 购买道具
function socketHelper:hpxj_buy(callback,num)
    self:sendReq("active.hpxj.buy",{num=num},callback)
end

-- 鸿运满载 get
function socketHelper:hymz_get(callback)
    self:sendReq("active.hymz.get",{},callback)
end

-- 鸿运满载 选择奖励
function socketHelper:hymz_choose(callback,idx1,idx2)
    self:sendReq("active.hymz.choose",{idx1=idx1,idx2=idx2},callback)
end

-- 鸿运满载 抽奖
function socketHelper:hymz_lottery(callback,idx)
    self:sendReq("active.hymz.lottery",{idx=idx},callback)
end

-- 鸿运满载 抽奖日志
function socketHelper:hymz_getLog(callback)
    self:sendReq("active.hymz.getlog",{},callback)
end

-- 鸿运满载 购买道具
function socketHelper:hymz_buyProp(callback,num)
    self:sendReq("active.hymz.buydp",{num=num},callback)
end

-- 鸿运满载 购买礼包
function socketHelper:hymz_buyGift(callback)
    self:sendReq("active.hymz.buyrl",{},callback)
end

-- 元宵城堡 开箱子
function socketHelper:yxcb_open(callback,id,num)
    self:sendReq("active.yxcb.openbox",{id=id,num=num},callback)
end

-- 元宵城堡 领取灯笼奖励
function socketHelper:yxcb_exchange(callback,num)
    self:sendReq("active.yxcb.exchange",{num=num},callback)
end

-- 元宵城堡 领取宝箱奖励
function socketHelper:yxcb_lantern(callback)
    self:sendReq("active.yxcb.lantern",{},callback)
end

-- 元宵城堡 领取地图城堡奖励
function socketHelper:yxcb_receive(callback,targetid,protect)
    self:sendReq("active.yxcb.receive",{targetid=targetid,protect=protect},callback)
end

-- 元宵城堡 地图城堡数据获取
function socketHelper:yxcb_getBuildData(callback,targetid,protect)
    self:sendReq("active.yxcb.getlog",{targetid=targetid,protect=protect},callback)
end

--cmd: active.ksdb.buy num sid
function socketHelper:ksdb_buy(num, sid, callback)
    self:sendReq("active.ksdb.buy",{num=num, sid=sid},callback)
end

--cmd: active.ksdb.getlog
function socketHelper:ksdb_getlog(callback)
    self:sendReq("active.ksdb.getlog",{},callback)
end

--cmd: active.ksdb.open u
-- 说明 :
-- u=1是使用道具打磨
-- num=1 打磨几次 打磨最后一次是大奖 然后se字段没有了需要重新购买原石
function socketHelper:ksdb_open(u, num, callback)
    self:sendReq("active.ksdb.open",{u=u, num=num},callback)
end

--cmd: active.ksdb.stone
-- 说明 :
-- cost==1 是用钻石购买原石。否则是用道具购买。c=0的时候，后台是什么都不消耗。第一次给的免费原石
function socketHelper:ksdb_stone(cost, callback)
    self:sendReq("active.ksdb.stone",{cost=cost},callback)
end

--放弃原石
--cmd: active.ksdb.giveup
function socketHelper:ksdb_giveup(callback)
    self:sendReq("active.ksdb.giveup",{},callback)
end


--cmd: active.ccmz.stone
-- 说明 :
-- cost==1 是用钻石购买原石。否则是用道具购买。c=0的时候，后台是什么都不消耗。第一次给的免费原石
function socketHelper:ccmz_stone(cost, callback)
    self:sendReq("active.ccmz.stone",{cost=cost},callback)
end

--放弃原石
--cmd: active.ccmz.giveup
function socketHelper:ccmz_giveup(callback)
    self:sendReq("active.ccmz.giveup",{},callback)
end

--cmd: active.jwdj.get
function socketHelper:jwdj_get(callback)
    self:sendReq("active.jwdj.get",{},callback)
end

-- 降维打击日志
--cmd: active.jwdj.getlog
function socketHelper:jwdj_getlog(callback)
    self:sendReq("active.jwdj.getlog",{},callback)
end
-- 降维打击赋能
-- cmd: active.jwdj.draw
-- 说明 :
-- 参数 request.params.num= 赋能次数
--         request.params.f  是否用免费次数 =1是
--         request.params.p 是否用道具赋能  =1是
function socketHelper:jwdj_draw(num,f,p,callback)
    self:sendReq("active.jwdj.draw",{num=num,f=f,p=p},callback)
end
--降维打击进度奖励 num 领取次数
-- cmd: active.jwdj.reward
function socketHelper:jwdj_reward(num,callback)
    self:sendReq("active.jwdj.reward",{num=num},callback)
end

-- 天外来敌 初始化boss，侵略核心
function socketHelper:twld_init(callback)
    self:sendReq("active.twld.getboss",{},callback)
end

-- 天外来敌 攻击
function socketHelper:twld_attack(callback,num)
    self:sendReq("active.twld.attack",{num=num},callback)
end

-- 天外来敌 购买攻击道具
function socketHelper:twld_buyProp(callback,num)
    self:sendReq("active.twld.buy",{num=num},callback)
end

-- 天外来敌 排行榜
function socketHelper:twld_rankList(callback)
    self:sendReq("active.twld.getrank",{},callback)
end

-- 天外来敌 排行榜领奖
function socketHelper:twld_rankRwd(callback)
    self:sendReq("active.twld.rankreward",{},callback)
end

-- 天外来敌 日志
function socketHelper:twld_logList(callback)
    self:sendReq("active.twld.getlog",{},callback)
end

-- 天外来敌 抢夺侵略核心奖励
function socketHelper:twld_coreRwd(callback,rid)
    self:sendReq("active.twld.explore",{rid=rid},callback)
end

-- 天外来敌 任务进度宝箱领奖
function socketHelper:twld_boxRwd(callback)
    self:sendReq("active.twld.getJinduReward",{},callback)
end

-- 天外来敌 任务领奖
function socketHelper:twld_taskRwd(callback)
    self:sendReq("active.twld.taskreward",{},callback)
end

-- 投资计划 刷新数据
function socketHelper:tzjh_get(callback)
    self:sendReq("active.tzjh.get",{},callback)
end

-- 投资计划 投资
function socketHelper:tzjh_send(idx,callback)
    self:sendReq("active.tzjh.send",{idx=idx},callback)
end

-- 投资计划 自动派遣
function socketHelper:tzjh_doauto(callback)
    self:sendReq("active.tzjh.doauto",{},callback)
end

-- 投资计划 领取收益
function socketHelper:getTotalIncome(gid, idx, callback)
    self:sendReq("active.tzjh.income",{gid=gid, idx=idx},callback)
end

-- 投资计划 每日奖励
function socketHelper:getDailyReward(idx, callback)
    self:sendReq("active.tzjh.dailyRew",{idx=idx},callback)
end

-- 投资计划 购买道具
function socketHelper:tzjh_buysuprop(num,callback)
    self:sendReq("active.tzjh.buysuprop",{num=num},callback)
end

-- 投资计划 每日任务领奖
function socketHelper:tzjh_taskRwd(callback)
    self:sendReq("active.tzjh.taskreward",{},callback)
end

-- 投资计划 奖励记录
function socketHelper:tzjh_rLog(callback)
    self:sendReq("active.tzjh.getlog",{},callback)
end

-- 投资计划 解锁队列
function socketHelper:tzjh_unlockslot(idx,callback)
    self:sendReq("active.tzjh.unlockslot",{idx=idx},callback)
end

-- 投资计划 加速一个队列
function socketHelper:tzjh_accelerate(idx,callback)
    self:sendReq("active.tzjh.accelerate",{idx=idx},callback)
end

-- 投资计划 领一个奖励
function socketHelper:tzjh_takereward(idx,callback)
    self:sendReq("active.tzjh.takereward",{idx=idx},callback)
end

-- 投资计划 直购测试
function socketHelper:tzjh_zgTest(parStr, callback)
    self:sendReq("active.tzjh.testCharge",{product_name=parStr},callback)
end

--cmd: active.ccmz.refresh 参数 f 是否使用免费
function socketHelper:ccmz_refresh(f, callback)
    self:sendReq("active.ccmz.refresh",{f=f},callback)
end

--cmd: active.ccmz.getlog
function socketHelper:ccmz_getlog(callback)
    self:sendReq("active.ccmz.getlog",{},callback)
end

-- cmd: active.ccmz.open id b的下标
--传id字段就是开单个 传f字段=true 就是用免费次数
-- 不传就是开全部
function socketHelper:ccmz_open(id,f, callback)
    self:sendReq("active.ccmz.open",{id=id,f=f},callback)
end

-- cmd: active.ccmz.buy num
function socketHelper:ccmz_buy(num, callback)
    self:sendReq("active.ccmz.buy",{num=num},callback)
end

-- cmd: active.ccmz.get
function socketHelper:ccmz_get(callback)
    self:sendReq("active.ccmz.get",{},callback)
end

--cmd: active.ccmz.shopbuy 
--商店购买 id是配置下标。num是购买数量
function socketHelper:ccmz_shopbuy(id, num, callback)
    self:sendReq("active.ccmz.shopbuy",{id=id,num=num},callback)
end

--cmd: active.ccmz.reward
function socketHelper:ccmz_reward(callback)
    self:sendReq("active.ccmz.reward",{},callback)
end

--cmd: active.ccmz.claim
function socketHelper:ccmz_claim(callback)
    self:sendReq("active.ccmz.claim",{},callback)
end

--cmd: active.ccmz.receive
-- double =2 和宝藏雷达一样
function socketHelper:ccmz_receive(double, callback)
    self:sendReq("active.ccmz.receive",{double=double},callback)
end

--cmd: active.xyggq.shop
--商店购买sid是下标。num购买数量 
function socketHelper:xyggq_shop(sid, num, callback)
    self:sendReq("active.xyggq.shop",{sid=sid,num=num},callback)
end

--cmd: active.xyggq.choose
--idx是奖励的下标 一次都没抽的时候才能换
function socketHelper:xyggq_choose(idx, callback)
    self:sendReq("active.xyggq.choose",{idx=idx},callback)
end

--cmd: active.xyggq.get
function socketHelper:xyggq_get(callback)
    self:sendReq("active.xyggq.get",{},callback)
end

--cmd: active.xyggq.getlog
function socketHelper:xyggq_getlog(callback)
    self:sendReq("active.xyggq.getlog",{},callback)
end

--cmd: active.xyggq.open f=1是用免费次数 
function socketHelper:xyggq_open(f, callback)
    self:sendReq("active.xyggq.open",{f=f},callback)
end

--cmd: active.xyggq.refresh
function socketHelper:xyggq_refresh(callback)
    self:sendReq("active.xyggq.refresh",{},callback)
end

-- 入侵系统 刷新数据
function socketHelper:rqxt_get(callback)
    self:sendReq("active.rqxt.get",{},callback)
end

-- 入侵系统 抽奖
function socketHelper:rqxt_lottery(num, callback)
    self:sendReq("active.rqxt.lottery",{num=num},callback)
end

-- 入侵系统 买道具
function socketHelper:rqxt_buy(num, callback)
    self:sendReq("active.rqxt.buy",{num=num},callback)
end

-- 入侵系统 连线奖励
function socketHelper:rqxt_lineReward(callback)
    self:sendReq("active.rqxt.linereward",{},callback)
end

-- 入侵系统 刷新格子
function socketHelper:rqxt_refreshGrid(callback)
    self:sendReq("active.rqxt.refresh",{},callback)
end

-- 入侵系统 总连线奖励
function socketHelper:rqxt_getTopReward(callback)
    self:sendReq("active.rqxt.reward",{},callback)
end

-- 入侵系统 抽奖记录
function socketHelper:rqxt_rLog(callback)
    self:sendReq("active.rqxt.getlog",{},callback)
end

-- 入侵系统 任务奖励
function socketHelper:rqxt_getTaskReward(callback)
    self:sendReq("active.rqxt.taskreward",{},callback)
end

-- 幻海争锋 请求详情
function socketHelper:seawar_crossinit(callback)
    self:sendReq("seawar.start.crossinit",{},callback)
end

-- 幻海争锋 报名
function socketHelper:seawar_apply(round, callback)
    G_setCache("ac_hhzf_fight_log_redTip", "0")
    self:sendReq("seawar.start.apply",{round=round},callback)
end

-- 幻海争锋 更换场次
function socketHelper:seawar_change(round, callback)
    self:sendReq("seawar.start.change",{round=round},callback)
end

-- 幻海争锋 设置部队
function socketHelper:seawar_setinfo(callback,troopType,tb)
    tb=GF_reqAddTroops(tb,G_FIGHT_TYPE_hhzf1-1+tb.line)
    if G_checkSystemIsForbid(troopType,"airship") == true then
        tb.airship = nil
    end
    if G_checkSystemIsForbid(troopType,"mecha") == true then
        tb.mecha = nil
    end
    if G_checkSystemIsForbid(troopType,"equip") == true then
        tb.equip = nil
        tb.sequipSkill = nil
    end
    if G_checkSystemIsForbid(troopType,"plane") == true then
        tb.plane = nil
    end
    if G_checkSystemIsForbid(troopType,"aitroops") == true then
        tb.at = nil
    end
    if G_checkSystemIsForbid(troopType,"hero") == true then
        tb.hero = nil
        tb.heroList = nil
    end
    self:sendReq("seawar.start.setinfo",tb,callback)
end

-- 幻海争锋 退还部队
function socketHelper:seawar_addtank(callback)
    self:sendReq("seawar.start.addtank",{},callback)
end

-- 幻海争锋 设置技能
function socketHelper:seawar_setskill(sids, callback)
    self:sendReq("seawar.start.setskill",{sids=sids},callback)
end

-- 幻海争锋 设置预备役
function socketHelper:seawar_reserve(fleetinfo, callback)
    self:sendReq("seawar.start.reserve",{fleetinfo=fleetinfo},callback)
end

-- 幻海争锋 排行榜
function socketHelper:seawar_rank(callback)
    self:sendReq("seawar.start.rank",{},callback)
end

-- 幻海争锋 领取任务奖励
function socketHelper:seawar_taskreward(callback)
    self:sendReq("seawar.start.taskreward",{},callback)
end

-- 幻海争锋 排行奖励
function socketHelper:seawar_rankreward(callback)
    self:sendReq("seawar.start.rankreward",{},callback)
end

-- 幻海争锋 商店购买
function socketHelper:seawar_buy(callback, sid, num)
    self:sendReq("seawar.start.buy",{sid=sid, num=num},callback)
end

-- 战地孤岛 初始化
function socketHelper:warLand_init(callback,tuid)
    self:sendReq("warland.opt.get",{tuid=tuid},callback)
end

-- 战地孤岛 摆放建筑
function socketHelper:warLand_setUp(callback,index,bid)
    self:sendReq("warland.opt.build",{index=index,bid=bid},callback)
end

-- 战地孤岛 移动建筑
function socketHelper:warLand_move(callback,index,nindex)
    self:sendReq("warland.opt.move",{index=index,nindex=nindex},callback)
end

-- 战地孤岛 建筑回收
function socketHelper:warLand_recover(callback,index)
    self:sendReq("warland.opt.recover",{index=index},callback)
end

-- 战地孤岛 抽奖
function socketHelper:warLand_lottery(callback,num)
    self:sendReq("warland.opt.lottery",{num=num},callback)
end

-- 战地孤岛 建筑升级
function socketHelper:warLand_upgrade(callback,index)
    self:sendReq("warland.opt.upgrade",{index=index},callback)
end

-- 战地孤岛 点赞
function socketHelper:warLand_good(callback,tuid)
    self:sendReq("warland.opt.like",{tuid=tuid},callback)
end

-- 战地孤岛 领取主基地产出
function socketHelper:warLand_reward(callback)
    self:sendReq("warland.opt.reward",{},callback)
end

-- 战地孤岛 排行榜
function socketHelper:warLand_rankList(callback)
    self:sendReq("warland.opt.ranklist",{},callback)
end

-- 战地孤岛 抽奖日志
function socketHelper:warLand_lotteryLog(callback)
    self:sendReq("warland.opt.log",{},callback)
end

-- 战地孤岛 建筑拆解
function socketHelper:warLand_buildReset(callback,bid)
    self:sendReq("warland.opt.decompose",{bid=bid},callback)
end


-- 军团研发 撞击
function socketHelper:jtyf_lottery(callback, num, free)
    self:sendReq("active.jtyf.lottery",{num=num, free=free},callback)
end

-- 军团研发 撞击日志
function socketHelper:jtyf_lotteryLog(callback)
    self:sendReq("active.jtyf.getlog",{},callback)
end

-- 军团研发 兑换杰出奖励
function socketHelper:jtyf_exchange(callback, num, i)
    self:sendReq("active.jtyf.exchange",{num=num, i=i},callback)
end

-- 军团研发 提交报告
function socketHelper:jtyf_commit(callback, num)
    self:sendReq("active.jtyf.addscore",{num=num},callback)
end

-- 军团研发 贡献奖励
function socketHelper:jtyf_donateRwd(callback)
    self:sendReq("active.jtyf.taskreward",{},callback)
end

-- 军团研发 排行榜
function socketHelper:jtyf_rankList(callback)
    self:sendReq("active.jtyf.ranklist",{},callback)
end

-- 军团研发 排行榜领奖
function socketHelper:jtyf_rankRwd(callback,rank)
    self:sendReq("active.jtyf.rankreward",{rank=rank},callback)
end

-- 机甲整备 分解
function socketHelper:jjzb_resolve(cfgIndex,rnum,cost,callback)
    self:sendReq("active.jjzb.resolve",{idx=cfgIndex, cost=cost, num=rnum},callback)
end

-- 机甲整备 兑换
function socketHelper:jjzb_exchange(cfgIndex,enum,callback)
    self:sendReq("active.jjzb.exchange",{idx=cfgIndex, num=enum},callback)
end

-- 机甲整备 领礼包奖励
function socketHelper:jjzb_giftReward(cfgIndex,callback)
    self:sendReq("active.jjzb.greward",{idx=cfgIndex},callback)
end

-- 机甲整备 领特殊礼包奖励
function socketHelper:jjzb_reward(callback)
    self:sendReq("active.jjzb.reward",{},callback)
end

-- 孤岛巡游 任务奖励
function socketHelper:gdxy_task(callback)
    self:sendReq("active.gdxy.taskreward",{},callback)
end

-- 孤岛巡游 进度奖励
function socketHelper:gdxy_receive(idx, callback)
    self:sendReq("active.gdxy.reward",{},callback)
end

function socketHelper:gdxy_choose(cid, i, callback)
    self:sendReq("active.gdxy.check",{cid=cid, i=i},callback)
end

-- 孤岛巡游 抽奖
function socketHelper:gdxy_lottery(num, callback)
    self:sendReq("active.gdxy.lottery",{num=num},callback)
end

-- 孤岛巡游 抽奖日志
function socketHelper:gdxy_rLog(callback)
    self:sendReq("active.gdxy.getlog",{},callback)
end

-- 玩法整合 一键抽奖
function socketHelper:collectfunc_lottery(callback, heroTb)
    self:sendReq("user.collectfunc.lottery",{h=heroTb},callback)
end

-- 玩法整合 一键扫荡 （flag_n 是否扫荡对应模块）
function socketHelper:collectfunc_raid(callback, dona, flag_m)
    self:sendReq("user.collectfunc.raid",{dona=dona, memoir=flag_m},callback)
end

-- 失落海图 任务奖励
function socketHelper:slht_taskRwd(callback)
    self:sendReq("active.slht.task",{},callback)
end

-- 失落海图 选择大奖
function socketHelper:slht_chooseRwd(id, callback)
    self:sendReq("active.slht.choose",{id=id},callback)
end

-- 失落海图 解锁格子
function socketHelper:slht_unlockBox(typ, idx, callback)
    self:sendReq("active.slht.unlock",{typ=typ, idx=idx},callback)
end

-- 失落海图 提取奖励
function socketHelper:slht_extract(idx, double, free, callback)
    self:sendReq("active.slht.extract",{idx=idx, double=double, free=free},callback)
end

-- 失落海图 提取日志
function socketHelper:slht_rLog(callback)
    self:sendReq("active.slht.getlog",{},callback)
end

-- 失落海图 买道具
function socketHelper:slht_buy(callback, n)
    self:sendReq("active.slht.buy",{num=n},callback)
end