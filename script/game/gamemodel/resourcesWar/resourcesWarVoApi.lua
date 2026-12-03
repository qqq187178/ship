resourcesWarVoApi={}

function resourcesWarVoApi:updateData(data)
    if self.vo==nil then
        self.vo=resourcesWarVo:new()
    end
    self.vo:initWithData(data)

    -- if data.w then
    --     self.st=data.w.st
    --     self.et=data.w.et

    --     -- local t1=resourceFightCfg.preDays*24*3600
    --     -- local t2=resourceFightCfg.grabDays*24*3600
    --     -- local t3=resourceFightCfg.settleDays*24*3600
    --     -- self.et=data.w.st+t1+t2+t3
    -- end
end

function resourcesWarVoApi:getVo()
    return self.vo
end

function resourcesWarVoApi:setSt(st,et,r)
    self.st=st
    self.et=et
    self.r=r
end

function resourcesWarVoApi:getSt()
    return self.st
end

-- 是否是减产期
function resourcesWarVoApi:isjcq()
    local jcTimeTb=resourceFightCfg.reductionPeriod
    local zeroTime=G_getWeeTs(base.serverTime)
    if base.serverTime>jcTimeTb[1]*3600+zeroTime and base.serverTime<jcTimeTb[2]*3600+zeroTime then
        return true
    else
        return false
    end
end

function resourcesWarVoApi:getSelfTroopsVoTb(idx)
    local allTb=self:getAllCell()
    local selfTb=self:getVo().tInfoTb
    for k,v in pairs(allTb) do
        if v.vo.id==selfTb[idx][2] then
            return v.vo,selfTb[idx][1]
        end
    end
end

function resourcesWarVoApi:gotoCell(sx, sy, mapIdx)
    if mapIdx then
        local function callBack()
            self.mapSceneSp:resetMap(mapIdx)
            local scale=self:getCurMap().sceneScale
            self.mapSp:showFocus(sx*scale, sy*scale)
        end
        resourcesWarVoApi:resourceFight_getMapList(mapIdx, callBack)
    else
        local scale=self:getCurMap().sceneScale
        self.mapSp:showFocus(sx*scale, sy*scale)
    end
end

function resourcesWarVoApi:refreshMap()
    local function callBack(data)
        local allCellTb=self:getAllCell()
        for k,v in pairs(allCellTb) do
            v:updateCell()
        end
    end
    local mapIdx=resourcesWarVoApi:getVo().curMapIdx
    resourcesWarVoApi:resourceFight_getMapList(mapIdx, callBack)
end

-- 获取当前阶段受益基础值
function resourcesWarVoApi:getBaseNum(st,et)
    local cfg=resourceFightCfg
    if self:isjcq()==true then
        return cfg.reduceProductRate
    elseif st and et then
        local mt=cfg.cellTime
        local len=math.ceil((et-st)/mt)
        for k,v in pairs(cfg.timeScope) do
            if len<=v then
                return cfg.productRate[k]
            end
        end
    else
        return cfg.productRate[1]
    end
end

-- 每次修改同步后端
-- 每次修改同步后端
-- 每次修改同步后端
function resourcesWarVoApi:getCurSyNum(st, lt, et, mapIdx, cellIdx)
    local group=self:getVo().group
    local cfg=resourceFightCfg.map[group][mapIdx][cellIdx]
    local cfg=resourceFightCfg.cellList[group][cfg[1]][cfg[2]]
    
    local totalNum=self:getCurSyNum2(st, et, cfg)
    local sqNum=0
    if lt then
        sqNum=math.floor(self:getCurSyNum2(st, lt, cfg))
    end

    local maxNum=cfg.maxStore
    local getNum=math.min(maxNum, math.floor(totalNum-sqNum))
    return getNum
end

-- 每次修改同步后端
-- 每次修改同步后端
-- 每次修改同步后端
function resourcesWarVoApi:getCurSyNum2(st, et, cellCfg)
    local mt2=cellCfg.collectTime
    local yield=0
    for k,v in pairs(cellCfg.reward) do
        for m,n in pairs(v[1]) do
            if m~="index" then
                yield=n
            end
        end
    end
    local cfg=resourceFightCfg
    local mt=cfg.cellTime --变换收益的间隔
    local yield=yield*(mt/mt2) --变换收益的间隔时间产量

    -- 算出st-et之间一共几天，每天的0点时间戳，计算每天减产st和et
    local function getJCTb(st, et)
        local jcTimeTb=cfg.reductionPeriod
        local jcSt=jcTimeTb[1]
        local jcEt=jcTimeTb[2]
        local jcTb={}
        local zero_st=G_getWeeTs(st)
        local zero_et=G_getWeeTs(et)
        local curTime=zero_st
        while curTime<=zero_et do
            local jSt=curTime+jcSt*3600
            local jEt=curTime+jcEt*3600
            table.insert(jcTb, {jSt, jEt})
            curTime=curTime+24*60*60
        end
        if #jcTb<1 then
            jcTb={{0,0}}
        end
        print("jcq....")
        G_dayin(jcTb)
        return jcTb
    end

    local jsTb=getJCTb(st, et) --每个减收的时间节点{{st,et},{st,et}}
    -- 获取当前阶段受益基础值
    local function getSyNum(curIdx)
        for k,v in pairs(cfg.timeScope) do
            if curIdx<=v then
                return cfg.productRate[k]
            end
        end
        return cfg.productRate[#cfg.productRate]
    end

    -- 每个奖励阶段的收益
    local function hourFun(st, et)
        for k,v in pairs(jsTb) do
            if st>v[1] and st<v[2] and et>v[1] and et<v[2] then
                -- 都是减产期
                return 0,1
            elseif st>v[1] and st<v[2] then
                -- 减产期st(v[1])----正常期st----减产期et(v[2])----正常期et
                return (et-v[2])/mt, (v[2]-st)/mt
            elseif et>v[1] and et<v[2] then
                -- 正常期st-----减产期st(v[1])----正常期et----减产期et(v[2])
                return (v[1]-st)/mt, (et-v[1])/mt
            else
                -- 没有减产期
                return 1,0
            end
        end
    end

    local totalNum=0
    local len=math.ceil((et-st)/mt) --向上取整，零散时间最后处理
    -- 举例1个小时，正常产20个道具，减产期产10个 现在1个小时，curNum=1 
    -- 正常产出0.2个小时curb=0.2 jcb=0.8 产量就是1*0.2*20 + 1*0.8*10
    for i=1,len do
        local curNum=1*yield --当前阶段完成比例，比如1个小时的周期，30分钟那系数就是0.5
        if i==len then
            curNum=((et-st)%mt)/mt*yield
        end
        
        local syNum=getSyNum(i)*curNum --当前阶段收益值 当前系数x当前产量
        local jcNum=cfg.reduceProductRate*curNum --减产期收益值
        local curSt=st+mt*(i-1)
        local curEt=math.min(st+mt*i, et)
        local curb,jcb=hourFun(curSt, curEt) --正常期收益比例，减产期收益比例，比如间隔1小时，正常0.2小时，就是0.2，1小时产2个，就是产出0.4

        totalNum=totalNum+curb*syNum+jcb*jcNum
    end
    return totalNum
end

function resourcesWarVoApi:getRandomTb()
    return self.r or {1,5,8,3,6,4,2,7,10,9}
end

function resourcesWarVoApi:getMapRandomTb()
    local len=#resourceFightCfg.map[self.vo.group]
    local randomTb={}
    for i=1,len do
        table.insert(randomTb, i)
    end
    return randomTb
end

-- 更具格子的id寻找对应的行列id
function resourcesWarVoApi:getCellIdByIdx(mapIdx, cellId)
    local mapCfg=self:randomMapCfg()[mapIdx]

    for k,v in pairs(mapCfg) do
        if v[3]==cellId then
            local hNum,lNum=resourcesWarCellVoApi:getHLById(k)
            return hNum,lNum,v
        end
    end
    return nil,nil,nil
end

function resourcesWarVoApi:randomMapCfg()
    if self.mapCfg~=nil then
        return self.mapCfg
    end

    local randomTb=self:getRandomTb()
    local mapIdx=self.vo.group --当前用第几套基础模版
    local cfg=resourceFightCfg.map[mapIdx]

    local cfgTb=G_clone(cfg)
    local newCfg={}
    -- 打乱层
    local mapTb=self:getMapRandomTb()
    for k,v in pairs(mapTb) do
        newCfg[k]=cfgTb[v]

        -- 打乱组
        -- 225/10=22
        -- local len=math.floor(#newCfg[k]/#randomTb)

        -- 每行顺序打乱
        local hcfg={}
        for i=1,22 do
            for m,n in pairs(randomTb) do
                local idx=(i-1)*10
                hcfg[idx+m]=newCfg[k][idx+n]
            end
        end
        hcfg[221]=newCfg[k][221]
        hcfg[222]=newCfg[k][222]
        hcfg[223]=newCfg[k][223]
        hcfg[224]=newCfg[k][224]
        hcfg[225]=newCfg[k][225]

        -- local sortIdx=3 --代表排序的索引在配置里面的位置{类型，品质，索引}
        -- local function sortFun(a,b)
        --     if a and b and a[sortIdx]>b[sortIdx] and (a[sortIdx]%randomTb[1]==0 or a[sortIdx]%randomTb[2]==0) then
        --         return true
        --     end
        -- end
        -- table.sort(hcfg, sortFun)

        newCfg[k]=hcfg
    end
    self.mapCfg=newCfg
    return self.mapCfg
end

function resourcesWarVoApi:getCurTimeStr()
	local acTimeStr=activityVoApi:getActivityTimeStr(self.st, self.et)
    local passTime=base.serverTime-self.st
    local t1=resourceFightCfg.preDays*24*3600
    local time1=t1-passTime
    local t2=resourceFightCfg.grabDays*24*3600
    local time2=(t1+t2)-passTime
    local t3=resourceFightCfg.settleDays*24*3600
    local time3=(t1+t2+t3)-passTime
    local str=getlocal("resourceWar_lb4")
    self.canAtting=false
    if time1>0 then
    	str=getlocal("resourceWar_lb1", {G_getTimeStr(time1)})
    elseif time2>0 then
        self.canAtting=true
    	str=getlocal("resourceWar_lb2", {G_getTimeStr(time2)})
    elseif time3>0 then
    	str=getlocal("resourceWar_lb3", {G_getTimeStr(time3)})
    end
    return acTimeStr, str
end

function resourcesWarVoApi:initMap(mapLayer, layerNum, mapDataCfg, mapSceneSp)
    self.candClk=true --地图上能不能点击格子看这里，每次移动地图结束都会禁止点击，为了阻止移动地图时出发格子点击
    self.mapDataCfg=mapDataCfg
    self.mapHNum=mapCellHNum
    self.mapLNum=mapCellLNum
    self.mapSp=resourceWarMap:new(mapLayer, layerNum, mapDataCfg)
    self.mapSceneSp=mapSceneSp
end

function resourcesWarVoApi:resetMap(mapDataCfg)
    self.mapDataCfg=mapDataCfg
    self.mapSp:resetMap(mapDataCfg)
end

function resourcesWarVoApi:getCurMapData()
	return self.mapDataCfg
end

function resourcesWarVoApi:getCurMap()
    return self.mapSp
end

function resourcesWarVoApi:getAllCell()
    return self.mapSp.cellTb
end

function resourcesWarVoApi:setCanClk(candClk)
	self.candClk=candClk
end

function resourcesWarVoApi:getCanClk()
	return self.candClk
end

-- 优化层-最底层，比如格子
function resourcesWarVoApi:setMapCellNode(node)
	self.mapCellNode=node
end

function resourcesWarVoApi:getMapCellNode()
	return self.mapCellNode
end

-- 背景层
function resourcesWarVoApi:setMapBkgNode(node)
    self.mapBkgNode=node
end

-- 地图层，优化了
function resourcesWarVoApi:getMapBkgNode()
    return self.mapBkgNode
end

-- 背景层
function resourcesWarVoApi:setMapBkgNode2(node)
    self.mapBkgNode2=node
end

-- 地图层
function resourcesWarVoApi:getMapBkgNode2()
    return self.mapBkgNode2
end

-- 主要层，基本都放在了这里，未用优化(需要多个plist，优化会有层级问题)
function resourcesWarVoApi:setMapMainNode(node)
	self.mapMainNode=node
end

-- 地图层，优化了
function resourcesWarVoApi:getMapMainNode()
	return self.mapMainNode
end

-- 最上层，放些永远置顶的特效啥的
function resourcesWarVoApi:setMapEffNode(node)
	self.mapEffNode=node
end

function resourcesWarVoApi:getMapEffNode()
	return self.mapEffNode
end

function resourcesWarVoApi:getLastHelpTime()
    local lt=self:getVo().helper-base.serverTime
    -- if lt>0 then
    --     local t24=G_getWeeTs(base.serverTime)+24*60*60
    --     local curT=base.serverTime
    --     lt=t24-curT
    -- end
    return lt
end

function resourcesWarVoApi:curAttTroopsNum(cellId)
    local vo=self:getVo()
    if vo.times<1 then
        return "resourceWar_lb29"
    elseif vo.hasTroopsNum>=3 then
        return "resourceWar_lb28"
    elseif self:isjcq()==true and vo.mList[tostring(cellId)] and vo.mList[tostring(cellId)][1]==1 then
        return "resourceWar_lb41"
    elseif self.canAtting==false then
        return "resourceWar_lb42"
    end
    return nil
end

function resourcesWarVoApi:canAtt()
    if self.canAtting==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb42"),30)
    end
    return self.canAtting
end

function resourcesWarVoApi:showCellInfoDialog(layerNum, cellVo, mInfo)
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarCellInfoDialog"
    local tankInfo = resourceWarCellInfoDialog:new()
    tankInfo:init(layerNum, cellVo, mInfo)
end

function resourcesWarVoApi:isShowTips( ... )
    return false
end

function resourcesWarVoApi:isOpen()
    if self.st==nil or self.et==nil then
        return false
    end
    require "luascript/script/config/gameconfig/resourceFightCfg"
    local isLv=playerVoApi:getPlayerLevel()>=resourceFightCfg.openLv
    return isLv and base.serverTime>=self.st and base.serverTime<self.et
end

function resourcesWarVoApi:getOpenTime()
    return self.st, self.et
end

-- 能否领取奖励，vip助手领取的，被打返回的
function resourcesWarVoApi:getCanDrawReward()
    return self:getVo().r==1
end

-- 是否有可以领取的收集部队的资源
function resourcesWarVoApi:getTroopsDrawTb(idx)
    local info=self:getVo().tInfoTb[idx]
    
    if info[1]==nil then
        return false
    end

    local time=resourceFightCfg.collectWaitTime
    local st=tonumber(info[4])
    local lt=tonumber(info[5])
    local et=base.serverTime
    local drawNum=self:getCurSyNum(st, lt, et, tonumber(info[1]), tonumber(info[2]))

    if lt+time>et then
        return false,drawNum
    end

    if drawNum>0 then
        return true, drawNum
    else
        return false,0
    end
end

function resourcesWarVoApi:clearTroops(idx)
    local type=G_FIGHT_TYPE_rewourceWar1+idx-1
    print("resourcesWarVoApi...clean....", idx)
    heroVoApi:deleteHeroTroopsByType(type)
    tankVoApi:clearTanksTbByType(type)
    planeVoApi:setBattleEquip(type)
    superEquipVoApi:setBattleEquip(type)
    AITroopsFleetVoApi:deleteAITroopsByType(type)
    redEquipVoApi:clearBattleEquipSkill(type)
end

function resourcesWarVoApi:saveTroops(idx, tInfo)
    G_dayin(tInfo)
    print("resourcesWarVoApi...save....", idx)
    local heroTb=tInfo.hero
    local tankTb=tInfo.fleetInfo
    local planeId=tInfo.plane
    local equipId=tInfo.equip
    local aiTb=tInfo.aitroops
    local skillStr=tInfo.sequipSkill

    local type=G_FIGHT_TYPE_rewourceWar1+idx-1
    heroVoApi:setHeroTroopsByType(type,heroTb)
    for k,v in pairs(tankTb) do  
        tankVoApi:setTanksByType(type,k,v[1],v[2])  
    end
    planeVoApi:setBattleEquip(type, planeId)
    superEquipVoApi:setBattleEquip(type, equipId)
    AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
    redEquipVoApi:setBattleEquipSkill(type,skillStr)
    -- 保存飞艇
    GF_setTroops(type, tInfo)
end

function resourcesWarVoApi:showLogDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarLogDialog"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarReportDialog"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarReportDetailDialog"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarReportVoApi"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarReportVo"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarLogTab2"
    local td=resourceWarLogDialog:new()
    local tbArr = {getlocal("resourceWar_log_Lb2"), getlocal("resourceWar_log_Lb3")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("resourceWar_log_Lb1"),true,layerNum+1)
    sceneGame:addChild(dialog,layerNum)
end

function resourcesWarVoApi:setCrossIp(ip)
    self.crossIp = ip
end

function resourcesWarVoApi:getCrossIp()
    return self.crossIp or base.serverIp
end

-- 获取地图列表
function resourcesWarVoApi:resourceFight_getMapList(m, callBack)
    -- - st: 活动开始时间 - m: 地图号
    local st=self:getSt()
    local httpUrl="http://"..self:getCrossIp().."/tank-server/public/index.php/resourceFight/resourceFight/getMapList?"
    local reqTb = {st=st, m=m}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    print("resourceFight_getMapList", retStr, st, m)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            self:updateData(retData.resourceFight)
            if callBack then
                callBack()
            end
        end
    end
end

-- 获取cell信息
function resourcesWarVoApi:resourceFight_getCellInfo(i, callBack)
    -- - st: 活动开始时间 - m: 地图号
    local st=self:getSt()
    local m=self:getVo().curMapIdx
    local httpUrl="http://"..self:getCrossIp().."/tank-server/public/index.php/resourceFight/resourceFight/getMapInfo?"
    local reqTb = {st=st, m=m, i=i}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    print("resourceFight_getCellInfo", retStr, st, m, i)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.resourceFight and retData.resourceFight.mInfo)
            end
        end
    end
end

-- 获取战斗日志列表
function resourcesWarVoApi:resourceFight_getBattleLogList(callBack)
    local st=self:getSt()
    local u=playerVoApi:getUid()
    local httpUrl="http://"..self:getCrossIp().."/tank-server/public/index.php/resourceFight/resourceFight/getBattleLogList?"
    local reqTb = {st=st, u=u}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    print("resourceFight_getBattleLogList", retStr, u)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data)
            end
        end
    end
end

-- 获取战斗日志详情
function resourcesWarVoApi:resourceFight_getBattleLogDetail(ts, callBack)
    local st=self:getSt()
    local u=playerVoApi:getUid()
    local httpUrl="http://"..self:getCrossIp().."/tank-server/public/index.php/resourceFight/resourceFight/getBattleLogDetail?"
    local reqTb = {st=st, u=u, ts=ts}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    print("resourceFight_getBattleLogDetail", retStr, u)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if retData and retData.data then
                local tb1=G_Json.decode(retData.data)
                local report=G_Json.decode(tb1 and tb1[8] or {})
                tb1[8]=report
                -- 各种写死转json，后端说这么写性能好?
                if callBack then
                    callBack(tb1)
                end
            end
        end
    end
end

-- 获取资源日志
function resourcesWarVoApi:resourceFight_getResourceList(callBack)
    local st=self:getSt()
    local u=playerVoApi:getUid()
    local httpUrl="http://"..self:getCrossIp().."/tank-server/public/index.php/resourceFight/resourceFight/getResourceList?"
    local reqTb = {st=st, u=u, ts=ts}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    print("resourceFight_getResourceList", retStr, st, u, ts)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data)
            end
        end
    end
end

-- 获取资源箱日志
function resourcesWarVoApi:resourceFight_getResourceBoxList(callBack)
    local st=self:getSt()
    local u=playerVoApi:getUid()
    local httpUrl="http://"..self:getCrossIp().."/tank-server/public/index.php/resourceFight/resourceFight/getResourceBoxList?"
    local reqTb = {st=st, u=u, ts=ts}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    print("resourceFight_getResourceList", retStr, st, u, ts)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data)
            end
        end
    end
end


function resourcesWarVoApi:dispose()
    self.st=nil
    self.et=nil
    self.r=nil
    self.vo=nil
    self.mapSceneSp=nil
    self.mapSp=nil
    self.mapCfg=nil
    self.crossIp = nil
end
