require "luascript/script/config/gameconfig/warLandCfg"

-- 战地孤岛系统 api
warLandVoApi=
{   
    initTime = nil, -- 是否初始化

    productTime = nil, -- 生产时间
    bagList = nil, -- 仓库
    propList = nil, -- 道具
    rankList = nil, -- 排行榜
    goodData = nil, -- 我的点赞数据
    lastShareTime = 0, -- 上次分享时间
    curDataUid = nil, -- 当前数据uid，如果非本人id，则不刷新总加成属性
    totalAttTb = {}, -- 总属性表
    lotteryTimes = nil, -- 抽奖次数
    
    -- 共用成员变量，当前显示谁的岛，下方变量存储的就是谁的数据
    buildData = {}, -- 格子数据 key：gridId1_gridId2_...  value：buildKey
    gridOccupyMap = {}, -- 格子占据情况 key: gridId(string)
    goodNum = nil, -- 点赞数量
    goodNumTime = nil, -- 点赞时间
    showValue = nil, -- 繁荣度
    forbidPosTb = nil, -- 禁用坐标表
}

function warLandVoApi:initParam()

    self.MAP_X_MAX = 3600  -- 横向最大像素
    self.MAP_Y_MAX = 3600  -- 纵向最大像素

    self.MAP_WIDTH = self:getCfg("boxNum")[1]  -- 横向格子数(必须偶数)
    self.MAP_HEIGHT = self:getCfg("boxNum")[2]  -- 纵向格子数(必须偶数)

    -- 45度菱形格子标准尺寸（建筑游戏最通用）
    self.TILE_W = 128   -- 格子宽
    self.TILE_H = 64    -- 格子高（比例 2:1）

    self.HALF_W = self.TILE_W / 2
    self.HALF_H = self.TILE_H / 2

    -- 屏幕中心点（让地图居中显示）
    self.SCREEN_CENTER_X = self.MAP_X_MAX/2
    self.SCREEN_CENTER_Y = self.MAP_Y_MAX/2

    self.xRange = {-(self.MAP_WIDTH/2), (self.MAP_WIDTH/2-1)}
    self.yRange = {-(self.MAP_HEIGHT/2), (self.MAP_HEIGHT/2-1)}
end

-- 清理数据
function warLandVoApi:clear()
    self.initTime = nil
    self.productTime = nil
    self.showValue = nil
    self.bagList = nil
    self.propList = nil
    self.rankList = nil
    self.buildData = {}
    self.gridOccupyMap = {}
    self.goodNum = nil
    self.goodNumTime = nil
    self.goodData = nil
    self.lastShareTime = 0
    self.curDataUid = nil
    self.totalAttTb = {}
    self.lotteryTimes = nil
    self.forbidPosTb = nil
end

-- 本服数据同步
function warLandVoApi:initData(data, refreshAttFlag)

    self:initParam()

    if data then

        self.initTime = base.serverTime
        
        if data.ptime then
            self.productTime = data.ptime
        end

        if data.value then
            self.showValue = data.value
        end
        
        if data.binfo then
            self.bagList = data.binfo
        end

        if data.props then
            self.propList = data.props
        end

        if data.builds then
            self.buildData = data.builds
            self:refreshGridOccupyMap()

            if G_checkIsSameNumber(self.curDataUid, playerVoApi:getUid()) == true or refreshAttFlag == true then
                self:refreshTotalAttTb()
            end
        end

        if data.info then

            if data.info.d and G_checkIsSameNumber(self.curDataUid, playerVoApi:getUid()) == true then
                self.lotteryTimes = data.info.d
            end

            if data.info.l then
                self:setGoodNum(data.info.l[3])
                self:setGoodNumTime(data.info.l[4])
            else
                self:setGoodNum(0)
                self:setGoodNumTime(0)
            end
        end
    end
end

function warLandVoApi:getCfg(key)
    if key then
        return warLandCfg[key]
    else
        return warLandCfg
    end
end

-- 系统开启等级
function warLandVoApi:getOpenLv()
    return self:getCfg("openLv")
end

-- 系统显示等级
function warLandVoApi:getBuildShowLv()
    return self:getCfg("showLv")
end

function warLandVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

function warLandVoApi:checkOpen()
    if G_checkSwitchOpen("warLandSwitch") == true and self:checkOpenLv() == true then
        return true
    else
        return false
    end
end

-- 请求初始化数据
function warLandVoApi:requestInit(callBack, uid)
    local tmpUid = self.curDataUid
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            self.curDataUid = uid

            if sData.data and sData.data.warLand and sData.data.warLand.info and sData.data.warLand.info.l then
                -- 请求自己的数据，则同步点赞数据，用于验证限制次数和跨天
                if G_checkIsSameNumber(uid, playerVoApi:getUid()) == true then
                    self:initGoodData(sData.data.warLand.info.l)
                end
                self:setGoodNum(sData.data.warLand.info.l[3] or 0)
            end

            if callBack then
                callBack()
            end
        else
            self.curDataUid = tmpUid
        end
    end
    self.curDataUid = uid
    socketHelper:warLand_init(requestCallBack, uid)
end

-- 摆放建筑
function warLandVoApi:requestSetUp(callBack, index, bid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_setUp(requestCallBack, index, bid)
end

-- 移动建筑
function warLandVoApi:requestMove(callBack, index, nindex)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_move(requestCallBack, index, nindex)
end

-- 建筑回收
function warLandVoApi:requestRecover(callBack, index)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_recover(requestCallBack, index)
end

-- 抽奖
function warLandVoApi:requestLottery(callBack, num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    socketHelper:warLand_lottery(requestCallBack, num)
end

-- 建筑升级
function warLandVoApi:requestUpgrade(callBack, index)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_upgrade(requestCallBack, index)
end

-- 点赞
function warLandVoApi:requestGood(callBack, tuid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if sData.data and sData.data.warLand and sData.data.warLand.info and sData.data.warLand.info.l then
                self:initGoodData(sData.data.warLand.info.l)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_good(requestCallBack, tuid)
end

-- 领取主基地产出
function warLandVoApi:requestReward(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    socketHelper:warLand_reward(requestCallBack)
end

-- 排行榜
function warLandVoApi:requestRankList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.ranklist then
                self.rankList = sData.data.ranklist
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_rankList(requestCallBack)
end

-- 抽奖日志
function warLandVoApi:requestLotteryLog(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.report)
            end
        end
    end
    socketHelper:warLand_lotteryLog(requestCallBack)
end

-- 建筑拆解
function warLandVoApi:requestBuildReset(callBack, bid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warLand_buildReset(requestCallBack, bid)
end

-- 显示岛屿城建界面(!!!!不可直接使用此方法，入口是showCityHandler!!!!)
function warLandVoApi:showCityDialog(layerNum, landData)
    require "luascript/script/game/scene/gamedialog/warLand/warLandCityDialog"
    local td=warLandCityDialog:new(landData)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 进入战地孤岛界面的入口
function warLandVoApi:showCityHandler(layerNum, landData)

    if self:checkOpenLv()==false then
        G_showTipsDialog(getlocal("port_scene_building_unlockTip",{getlocal("warLand_title"),self:getOpenLv()}))
        do return end
    end

    if landData == nil then
        landData = {uid=playerVoApi:getUid(), name=playerVoApi:getPlayerName()}
    end
    
    local function showDialog()
        self:showCityDialog(layerNum+1, landData)
    end
    self:requestInit(showDialog, landData.uid)
end

-- 排行榜
function warLandVoApi:showRankDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warLand/warLandRankDialog"
        local td=warLandRankDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienMines_rank"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestRankList(showDialog)
end

-- 抽奖
function warLandVoApi:showLotteryDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/warLand/warLandLotteryDialog"
    local td=warLandLotteryDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("warLand_lotteryTitle"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 仓库
function warLandVoApi:showBagDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/warLand/warLandBagDialog"
    local td=warLandBagDialog:new()
    local tabs = {getlocal("sample_build_name_10"), getlocal("superEquip_btn_book")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("sample_build_name_10"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 建筑详情
function warLandVoApi:showBuildDetailSD(layerNum,parent,dType,buildKey,gridKey,tabType,levelUpCallBack)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warLand/warLandBuildDetailSD"
        local td=warLandBuildDetailSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("warLand_buildDetail"), width=540, height=550, dType=dType, buildKey=buildKey, gridKey=gridKey, tabType=tabType, closeCallBack=levelUpCallBack}
        td:init(params)
    end
	showDialog()
end

-- 属性总览
function warLandVoApi:showTotalAttSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warLand/warLandTotalAttSD"
        local td=warLandTotalAttSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("battlebuff_overview"), width=540}
        td:init(params)
    end
	showDialog()
end

-- 抽奖日志
function warLandVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/warLand/warLandLotteryLogSD"
        local td=warLandLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("warLand_lotteryLog"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

-- 建筑拆解
function warLandVoApi:showBuildResetSD(layerNum,parent,buildKey)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warLand/warLandBuildResetSD"
        local td=warLandBuildResetSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("warLand_reset"), width=540, height=450, buildKey=buildKey}
        td:init(params)
    end
	showDialog()
end

function warLandVoApi:getBuildNum(buildKey)
    local bRet = 0
    if self.bagList and self.bagList[buildKey] then
        bRet = self.bagList[buildKey]
    end
    return bRet
end

-- 仓库列表
function warLandVoApi:getBagList(targetBuildKey)
    local bRet = {}
    if self.bagList then
        local targetVo = nil
        for k, v in pairs(self.bagList) do
            local cfg = self:getBuildCfg(k)
            if cfg and cfg.t ~= 1 then
                local vo = {}
                vo.buildKey = k
                vo.num = v
                if G_checkIsSameString(targetBuildKey, k) == true then
                    targetVo = vo
                else
                    table.insert(bRet, vo)
                end
            end
        end
        local function sortHandler(a, b)
            local aCfg = self:getBuildCfg(a.buildKey)
            local bCfg = self:getBuildCfg(b.buildKey)
            if aCfg and bCfg then
                if aCfg.q == bCfg.q then
                    return aCfg.t < bCfg.t
                end
                return aCfg.q > bCfg.q
            end
            return false
        end
        table.sort(bRet, sortHandler)
        if targetBuildKey and targetVo then
            table.insert(bRet, 1, targetVo)
        end
    end
    return bRet
end

-- 图鉴列表
function warLandVoApi:getBookList()
    local bRet = {}
    local list = self:getCfg("buildings")
    for k, v in pairs(list) do
        local vo = {}
        vo.buildKey = v
        table.insert(bRet, vo)
    end
    local function sortHandler(a, b)
        local aCfg = self:getBuildCfg(a.buildKey)
        local bCfg = self:getBuildCfg(b.buildKey)
        if aCfg and bCfg then
            if aCfg.q == bCfg.q then
                return aCfg.t < bCfg.t
            end
            return aCfg.q > bCfg.q
        end
        return false
    end
    table.sort(bRet, sortHandler)
    return bRet
end

function warLandVoApi:getBuildCfg(buildKey)
    local cfg = self:getCfg("buildList")
    if cfg then
        return cfg[buildKey]
    end
end

-- 地图使用的建筑图片
function warLandVoApi:getBuildPic(buildKey, flag)
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        if flag == true then
            if (cfg.t == 6 or cfg.t == 10 or cfg.t == 14 or cfg.t == 18) then
                return "warLand_build_"..cfg.t.."_anim0.png", "warLand_build_"..cfg.t.."_anim"
            elseif cfg.t == 2 then
                return "warLand_build_2_anim1.png", "warLand_build_2_anim"
            else
                return "warLand_build_"..cfg.t..".png"
            end
        else
            return "warLand_build_"..cfg.t..".png"
        end
    end
    return "warLand_build_5.png"
end

-- 建筑详情大图
function warLandVoApi:getBuildDetailPic(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        return "warLand_buildDetail_"..cfg.t..".png"
    end
    return "warLand_buildDetail_5.png"
end

-- 建筑icon
function warLandVoApi:getBuildIconPic(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        -- 一级建筑的key
        local buildBaseKey = self:getCfg("buildings")[cfg.t]
        return "warLand_propIcon_"..buildBaseKey..".png"
    end
    return "warLand_propIcon_b501.png"
end

function warLandVoApi:getBuildNameStr(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        return getlocal("warLand_buildName_"..cfg.t)
    end
    return getlocal("world_war_landType_unknow")
end

function warLandVoApi:getBuildLv(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        return cfg.l
    end
    return 1
end

function warLandVoApi:getMainBuildLv()
    local buildData = self:getBuildData()
    for k, v in pairs(buildData) do
        local cfg = self:getBuildCfg(v)
        if cfg and cfg.t == 1 then
            return cfg.l
        end
    end
    return 1
end

function warLandVoApi:setGridOccupyMap(x,y,buildKey)
    local gridId = self:xyToNumber(x, y)
    self.gridOccupyMap[tostring(gridId)] = buildKey
end

function warLandVoApi:getGridOccupyMap(x,y)
    local gridId = self:xyToNumber(x, y)
    return self.gridOccupyMap[tostring(gridId)]
end

-- 检测格子是否为空
function warLandVoApi:checkGridCanSetUp(x,y)
    if self:getGridOccupyMap(x,y) == nil and self:checkGridIsForbid(x,y) == false then
        return true
    else
        return false
    end
end

function warLandVoApi:isInMap(x, y)
        return x >= self.xRange[1] and x <= self.xRange[2] and y >= self.yRange[1] and y <= self.yRange[2]
    end

-- 建筑占据的格子列表，转为一个字符串Key，用于跟后端交互
function warLandVoApi:getBuildGridKey(tb)
    
    if tb == nil or #tb == 0 then
        do return nil end
    end

    local tmp = {}
    for k, v in pairs(tb) do
        local gridId = self:xyToNumber(v.x, v.y)
        table.insert(tmp, gridId)
    end

    local sortFunc = function(a, b)
		return a < b
	end
	table.sort(tmp, sortFunc)

    local bRet = nil
    for k, v in pairs(tmp) do
        if bRet == nil then
            bRet = tostring(v)
        else
            bRet = bRet .. "_" .. v 
        end
    end

    return bRet
end

-- 将格子key转为格子列表
function warLandVoApi:gridKeyToGridList(gridKey)
    local tmp = Split(gridKey, "_")
    local bRet = {}
    for k, v in pairs(tmp) do
        local x, y = self:numberToXy(tonumber(v))
        if self:isInMap(x, y) == true then
            table.insert(bRet, {x=x, y=y})
        end
    end
    return bRet
end

-- 取所有格子像素x,y的中心x,y，用于摆放建筑
function warLandVoApi:getGridListCenterPos(xyTb)
    local x, y = 0, 0
    local count = #xyTb
    for k, v in pairs(xyTb) do
        x = x + v.x
        y = y + v.y
    end
    x = x / count
    y = y / count
    return x, y
end

-- 用格子列表，获取四个格子像素坐标的中心点，用于摆放建筑
function warLandVoApi:getScreenPosByGridList(gridList)
    local xyTb = {}
    for kk, vv in pairs(gridList) do
        local px, py = self:xyToScreenPos(vv.x, vv.y)
        table.insert(xyTb, {x=px, y=py})
    end
    local x, y = self:getGridListCenterPos(xyTb)
    return x, y
end

-- 获取建筑占用格子的方向矩阵
function warLandVoApi:getBuildGridDirection(buildKey)
    local cfg = warLandVoApi:getBuildCfg(buildKey)
    if cfg then
        if cfg.t == 1 then -- 占4个格子，2*2
            return {{0, 0}, {-1, 0}, {-1, -1}, {0, -1}}
        elseif cfg.t == 2 or cfg.t == 5 then -- 占1个格子，1*1
            return {{0, 0}}
        elseif cfg.t == 3 then -- 占9个格子，3*3
            return {{0, 0}, {-1, 0}, {-1, -1}, {0, -1}, {0, 1}, {1, 0}, {1, 1}, {1, -1}, {-1, 1}}
        elseif cfg.t == 4 then -- 占5个格子，十字形
            return {{0, 0}, {-1, 0}, {0, -1}, {1, 0}, {0, 1}}
        else
            return {{0, 0}, {-1, 0}}
        end
    end
    return nil
end

-- 获取建筑名称位置偏移量
function warLandVoApi:getBuildNamePosDiff(buildKey)
    local xDiff, yDiff = 10, 80
    local cfg = warLandVoApi:getBuildCfg(buildKey)
    if cfg then
        if cfg.t == 1 then
            yDiff = 150
        elseif cfg.t == 2 then
            xDiff = 0
            yDiff = 85
        elseif cfg.t == 3 then
            xDiff = 0
            yDiff = 150
        elseif cfg.t == 4 then
            yDiff = 75
        end
    end
    return xDiff, yDiff
end

-- 获取建筑操作按钮位置偏移量
function warLandVoApi:getBuildOperatePosDiff(buildKey)
    local xDiff, yDiff = 10, -50
    local cfg = warLandVoApi:getBuildCfg(buildKey)
    if cfg then
        if cfg.t == 1 then
            yDiff = -55
        elseif cfg.t == 2 then
            xDiff = 0
            yDiff = -20
        elseif cfg.t == 3 then
            xDiff = 0
            yDiff = -100
        end
    end
    return xDiff, yDiff
end

-- 获取建筑操作按钮排列位置坐标
function warLandVoApi:getBuildOperateBtnInfo(buildKey)
    local posTb = {
        [2]={ccp(80, 26), ccp(180, 26)}, -- 1详情 2移动
        [3]={ccp(60, 36), ccp(130, 21), ccp(200, 36)}, -- 1详情 2移动 3回收
        [4]={ccp(45, 43), ccp(100, 25), ccp(160, 25), ccp(215, 43)} -- 1详情 2移动 3回收 4升级
    }
    local cfg = warLandVoApi:getBuildCfg(buildKey)
    if cfg then
        local btnList = {1, 2} -- 详情 移动 必有
        if cfg.t ~= 1 then -- 主基地没有回收按钮
            table.insert(btnList, 3)
        end
        if cfg.l < self:getCfg("maxLv") then
            table.insert(btnList, 4)
        end
        return btnList, posTb[#btnList]
    end
end

function warLandVoApi:getBuildArrowWidth(buildKey)
    local bRet = {}
    local arrowSpPos = {{-1,1},{-1,-1},{1,-1},{1,1}}
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        if cfg.t == 1 then
            bRet = {{-105, 52}, {-105, -52}, {105, -52}, {105, 52}}
        elseif cfg.t == 2 or cfg.t == 5 then
            bRet = {{-72, 34}, {-72, -34}, {72, -34}, {72, 34}}
        elseif cfg.t == 3 or cfg.t == 4 then
            bRet = {{-128, 64}, {-128, -64}, {128, -64}, {128, 64}}
        else
            bRet = {{-72, 48}, {-85, -48}, {72, -48}, {85, 48}}
        end
    end
    return bRet
end

function warLandVoApi:getBuildOkAndCancelBtnPos(buildKey)
    local bRet = {}
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        if cfg.t == 1 then
            bRet = {{50, -55}, {-50, -55}}
        elseif cfg.t == 2 or cfg.t == 5 then
            bRet = {{40, -45}, {-40, -45}}
        elseif cfg.t == 3 then
            bRet = {{50, -100}, {-50, -100}}
        elseif cfg.t == 4 then
            bRet = {{50, -70}, {-50, -70}}
        else
            bRet = {{50, -50}, {-50, -50}}
        end
    end
    return bRet
end

-- 屏幕像素点(px,py) → 网格矩阵坐标(x,y)
function warLandVoApi:screenPosToXy(px, py)
    -- 先减去地图屏幕偏移
    local ox = px - self.SCREEN_CENTER_X
    local oy = py - self.SCREEN_CENTER_Y

    -- 逆算等轴菱形坐标
    local x = (ox / self.HALF_W + oy / self.HALF_H) / 2
    local y = (oy / self.HALF_H - ox / self.HALF_W) / 2

    -- 四舍五入取整，得到所在格子
    return math.floor(x + 0.5), math.floor(y + 0.5)
end 

-- 网格矩阵 转 屏幕坐标
function warLandVoApi:xyToScreenPos(x,y)
    local px = (x - y) * self.HALF_W + self.SCREEN_CENTER_X
    local py = (x + y) * self.HALF_H + self.SCREEN_CENTER_Y
    return px, py
end

-- 网格矩阵 坐标转数字
function warLandVoApi:xyToNumber(x,y)
    local nx = x + self.MAP_WIDTH/2  -- 转为非负
    local ny = y + self.MAP_HEIGHT/2
    return ny * self.MAP_WIDTH + nx   -- 转成从0开始的数字
end

-- 网格矩阵 数字转坐标
function warLandVoApi:numberToXy(n)
    local nx = n % self.MAP_WIDTH
    local ny = math.floor(n / self.MAP_WIDTH)
    local x = nx - self.MAP_WIDTH/2
    local y = ny - self.MAP_HEIGHT/2
    return x, y
end

-- 获取建筑所占用的所有格子
function warLandVoApi:getBuildOccupyGrids(pos, buildKey)
       
    -- 输入当前格子(gx,gy)，返回四个相邻格子列表
    local function getNear4Grid(gx, gy)
        local dir = self:getBuildGridDirection(buildKey)
        local list = {}
        for k, v in pairs(dir) do
            local nx = gx + v[1]
            local ny = gy + v[2]
            if self:isInMap(nx, ny) == true then
                table.insert(list, {x = nx, y = ny})
            end
        end
        return list
    end

    -- 1. 点击屏幕点，得到当前格子
    local cx, cy = self:screenPosToXy(pos.x, pos.y)

    -- 2. 获取占用的所有格子
    local nearList = getNear4Grid(cx, cy)

    return nearList
end

function warLandVoApi:getXyRange()
    return self.xRange, self.yRange
end

-- 地图手动增加一个建筑
function warLandVoApi:addBuildData(gridKey, buildKey)
    if self.buildData then
        if self.buildData[gridKey] == nil then
            self.buildData[gridKey] = buildKey
            self:refreshGridOccupyMap()
        end
    end
end

-- 地图手动删除一个建筑
function warLandVoApi:deleteBuildData(gridKey)
    if self.buildData and self.buildData[gridKey] then
        self.buildData[gridKey] = nil
        self:refreshGridOccupyMap()
    end
end

function warLandVoApi:getBuildData(gridKey)
    if gridKey and self.buildData then
        return self.buildData[gridKey]
    end
    return self.buildData
end

-- 处理建筑摆放逻辑
function warLandVoApi:buildSetUpHandler(buildKey, gridTb, cb, oldGridKey)
    
    local cfg = self:getBuildCfg(buildKey)

    -- 检测格子数量
    if #gridTb ~= cfg.x then 
        cb(1)
        do return end
    end

    -- 检测所有格子都是空的
    for k, v in pairs(gridTb) do
        if self:checkGridCanSetUp(v.x, v.y) == false then
            cb(1)
            do return end
        end
    end
    
    local gridKey = self:getBuildGridKey(gridTb)

    local function rCallBack()
        cb(0)
    end

    if oldGridKey ~= nil then
        warLandVoApi:requestMove(rCallBack, oldGridKey, gridKey)
    else
        warLandVoApi:requestSetUp(rCallBack, gridKey, buildKey)
    end
end

function warLandVoApi:refreshGridOccupyMap()
    self.gridOccupyMap = {}
    local buildData = self:getBuildData()
    for k, v in pairs(buildData) do
        local gridList = self:gridKeyToGridList(k)
        for kk, vv in pairs(gridList) do
            self:setGridOccupyMap(vv.x, vv.y, k)
        end
    end
end

-- 获取已摆放生效的建筑数量
function warLandVoApi:getBuildSetUpNum(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    local bRet = 0
    local buildData = self:getBuildData()
    if buildData then
        for k, v in pairs(buildData) do
            local cfg2 = self:getBuildCfg(v)
            if cfg.t == cfg2.t then
                bRet = bRet + 1
            end
        end
    end
    return bRet
end

function warLandVoApi:checkBuildLimitNum(buildKey)
    local bRet = false
    local buildData = self:getBuildData()
    if buildData then
        local cfg = self:getBuildCfg(buildKey)
        if cfg then
            local sameTypeNum = self:getBuildSetUpNum(buildKey)
            if sameTypeNum < cfg.n then
                bRet = true
            end
        end
    end
    return bRet
end

function warLandVoApi:checkScreendPosHasBuild(px, py)
    local x, y = self:screenPosToXy(px, py)
    local gridKey = self:getGridOccupyMap(x, y)
    local buildKey = self:getBuildData(gridKey)
    if buildKey then
        return buildKey, gridKey
    end
end

-- 同步点赞数据
function warLandVoApi:initGoodData(data)
    if data then
        self.goodData = data
    end
end

-- 是否还可以点赞
function warLandVoApi:checkCanGood()
    local num = 0 -- 已经点赞次数
    if self.goodData then
        num = self.goodData[2] or 0
        if self.goodData[1] and self.goodData[1] > 0 and G_isToday(self.goodData[1]) == false then
            num = 0
        end
    end
    local leftNum = self:getCfg("likeLimit") - num
    return leftNum > 0
end

function warLandVoApi:setGoodNum(value)
    if value ~= nil then
        self.goodNum = tonumber(value) or 0
    end
end

-- 点赞数量
function warLandVoApi:getGoodNum()
    local bRet = self.goodNum or 0
    if self.goodNumTime and self.goodNumTime > 0 then
        local week_number_raw = tonumber(os.date("%W", base.serverTime))
        if G_checkIsSameNumber(week_number_raw, self.goodNumTime) == false then
            bRet = 0
        end
    end
    return bRet
end

function warLandVoApi:setGoodNumTime(value)
    if value ~= nil then
        self.goodNumTime = tonumber(value) or 0
    end
end

-- 繁荣度
function warLandVoApi:getBoomValue()
    return self.showValue or 0
end

function warLandVoApi:getRankList()
    return self.rankList or {}
end

function warLandVoApi:getPropNum(propKey)
    local bRet = 0
    if self.propList and self.propList[propKey] then
        bRet = self.propList[propKey]
    end
    return bRet
end

function warLandVoApi:getJumpFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "warLand_jump@"..zoneId.."@"..uid
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- flag  -- 0 不跳过 1 跳过
function warLandVoApi:setJumpFlag(flag)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "warLand_jump@"..zoneId.."@"..uid
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flag)
	CCUserDefault:sharedUserDefault():flush()
end

function warLandVoApi:getMapPicKey()
    return "m1"
end

function warLandVoApi:getMapSize()
    return CCSizeMake(self.MAP_X_MAX, self.MAP_Y_MAX)
end

-- 将岛屿分享到聊天
function warLandVoApi:shareMyWarLandToChat(layerNum)
	local function sendHandler(tag,object)
        local channelType=tag or 1
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        base.lastSendTime=base.serverTime
        local message=getlocal("warLand_shareText")
        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
        params.warLandData = {uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName()}
        if channelType==1 then
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
        else
            local aid=playerVoApi:getPlayerAid()
            if aid then
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
        end
        G_showTipsDialog(getlocal("ac_movgazh1_sendSuccess"))
        self.lastShareTime = base.serverTime
    end
    if self.lastShareTime>0 and (base.serverTime-self.lastShareTime)<60 then
        G_showTipsDialog(getlocal("unionDrill_invitePrompt",{60-(base.serverTime-self.lastShareTime)}))
    elseif allianceVoApi:isHasAlliance()==true then
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
        allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,sendHandler)
    else
        sendHandler(1)
    end
end

function warLandVoApi:checkBuildIsMaxLv(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg and cfg.u == nil then
        return true
    end
    return false
end

-- 获取此建筑满级的建筑key
function warLandVoApi:getBuildMaxKey(buildKey)
    local key = buildKey
    local cfg = self:getBuildCfg(buildKey)
    local maxLv = self:getCfg("maxLv")
    local sIdx = cfg.l
    for i = sIdx, maxLv, 1 do
        if self:checkBuildIsMaxLv(key) == true then
            do break end
        else
            key = cfg.u
            cfg = self:getBuildCfg(key)
        end
    end
    return key
end

function warLandVoApi:getBuildAtt(buildKey)
    local bRet = {}
    local cfg = self:getBuildCfg(buildKey)
    if cfg then
        for k, v in pairs(cfg.a) do
            local tmp = {}
            tmp[1] = getlocal("property_"..v)
            if cfg.t ~= 1 and v ~= "madeSpeed" and v ~= "colloctSpeed" then -- 主基地的属性没有对应战舰类型
                tmp[1] = getlocal("ship_name"..cfg.at).. G_getLS(""," ") .. tmp[1]
            end
            tmp[2] = cfg.v[k]
            tmp[3] = v
            table.insert(bRet, tmp)
        end
    end
    return bRet
end

function warLandVoApi:getBuildIconBgPic(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg and cfg.q then
        local colorTb = {"iconBg_blue.png", "iconBg_purple.png", "iconBg_orange.png", "iconBg_red.png"}
        return colorTb[cfg.q]
    end
end

function warLandVoApi:getBuildColor(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    if cfg and cfg.q then
        local colorTb = {G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange, G_ColorRedFlower}
        return colorTb[cfg.q]
    end
    return G_ColorEquipBlue
end

function warLandVoApi:refreshTotalAttTb()
    local bRet = {}
    local buildList = self:getBuildData()
    if buildList then
        for k, v in pairs(buildList) do
            local cfg = self:getBuildCfg(v)
            if cfg then
                for k, v in pairs(cfg.a) do
                    local fleetType = cfg.at
                    if cfg.t == 1 then -- 主基地属性 没有针对类型
                        fleetType = 99
                    end
                    if v == "madeSpeed" or v == "colloctSpeed" then
                        fleetType = 99
                    end
                    fleetType = tostring(fleetType)
                    if bRet[fleetType] == nil then
                        bRet[fleetType] = {}
                    end
                    if bRet[fleetType][v] == nil then
                        bRet[fleetType][v] = 0
                    end 
                    bRet[fleetType][v] = bRet[fleetType][v] + cfg.v[k]
                end
            end
        end
    end
    self.totalAttTb = bRet
end

-- 获取全部加成属性
-- fleetType: 针对战舰类型返回总属性 0=全体战舰 1=战列舰 2=潜艇 4=护卫舰 8=航空母舰 （针对类型，则不需要格式化，直接返回属性值）
function warLandVoApi:getTotalAtt(fleetType)

    if self.totalAttTb == nil then
        self:refreshTotalAttTb()
    end
    
    local bRet = {}
    if fleetType then -- 0代表全体，所有类型的战舰都需要加
        if self.totalAttTb["0"] then
            for k, v in pairs(self.totalAttTb["0"]) do
                if bRet[k] == nil then
                    bRet[k] = 0
                end
                bRet[k] = bRet[k] + v
            end
        end
        if self.totalAttTb[tostring(fleetType)] then
            for k, v in pairs(self.totalAttTb[tostring(fleetType)]) do
                if bRet[k] == nil then
                    bRet[k] = 0
                end
                bRet[k] = bRet[k] + v
            end
        end
    else
        local idxTb = {"99", "0", "1", "2", "4", "8"}
        -- 总属性加成界面显示，需要格式化
        for k, v in pairs(idxTb) do
            local tmp = self.totalAttTb[v]
            if tmp then
                local fTb = superEquipVoApi:getEquipAttUpForShow(tmp)
                for kk, vv in pairs(fTb) do
                    local tmp = {}
                    tmp[1] = getlocal("property_"..vv[1])
                    if G_checkIsSameString(v, "99") == false and vv[1] ~= "madeSpeed" and vv[1] ~= "colloctSpeed" then -- 主基地的属性没有对应战舰类型
                        tmp[1] = getlocal("ship_name"..v).. G_getLS(""," ") .. tmp[1]
                    end
                    tmp[2] = vv[2]
                    tmp[3] = vv[1]
                    table.insert(bRet, tmp)
                end
            end
        end
    end
    return bRet
end

-- 带兵量加成
function warLandVoApi:getTroopsAdd()
    local bRet = 0
    local attTb = self:getTotalAtt(99)
    if attTb and attTb.troopsAdd then
        bRet = attTb.troopsAdd
    end
    return bRet
end

-- 资源生产加成
function warLandVoApi:getMadeSpeed()
    local bRet = 0
    local attTb = self:getTotalAtt(99)
    if attTb and attTb.madeSpeed then
        bRet = attTb.madeSpeed
    end
    return bRet
end

-- 采集速度加成
function warLandVoApi:getCollectSpeed()
    local bRet = 0
    local attTb = self:getTotalAtt(99)
    if attTb and attTb.colloctSpeed then
        bRet = attTb.colloctSpeed
    end
    return bRet
end

-- 获取主基地产出军章的状态 0=空 1=有可领 2=满
function warLandVoApi:getProductStatus()
   
    local status, percent = 0, 0

    if self.productTime and self.productTime > 0 then
        
        local medalOutput, medalCapacity = 0, 0
        local mainBuildAttData = self:getTotalAtt(99)
        if mainBuildAttData then
            medalOutput = mainBuildAttData.medalOutput or 0
            medalCapacity = mainBuildAttData.medalCapacity or 0
        end

        local cur = math.floor((base.serverTime - self.productTime) / 60) * medalOutput

        if cur >= medalCapacity then
            status = 2
            cur = medalCapacity
            percent = 1
        elseif cur > 0 then
            status = 1
            percent = cur / medalCapacity
        end
    end 

    return status, percent
end

-- 首次进入系统，替玩家把主基地摆放到地图中心
function warLandVoApi:firstSetUpMainBuild(cb, mainBuildKey)
    local xyTb = {{x=0, y=0}, {x=1, y=0}, {x=1, y=-1}, {x=0, y=-1}}
    self:buildSetUpHandler(mainBuildKey, xyTb, cb)
end

-- 抽奖消耗的道具数量
function warLandVoApi:getLotteryCostNum(num)
    local lotteryTimes = self.lotteryTimes or 0
    local bRet = 0
    local cfg1 = self:getCfg("drawNum")
    local cfg2 = self:getCfg("drawCost")
    local function getCostNum(times)
        local n = self:getCfg("initCost")
        for k, v in pairs(cfg1) do
            if times >= v then
                n = cfg2[k]
            end
        end
        return n
    end
    for i = 1, num, 1 do
        local idx = lotteryTimes + 1
        if idx > cfg1[#cfg1] then
            lotteryTimes = 0
            idx = lotteryTimes + 1
        end
        bRet = bRet + getCostNum(idx)
        lotteryTimes = lotteryTimes + 1
    end
    return bRet
end

-- 获取主基地的key和格子key
function warLandVoApi:getMainBuildKeyAndGridKey()
    local buildData = self:getBuildData()
    for k, v in pairs(buildData) do
        local cfg = self:getBuildCfg(v)
        if cfg and cfg.t == 1 then
            return v, k
        end
    end
end

-- 建筑图鉴是否解锁
function warLandVoApi:checkBuildIsOwn(buildKey)
    if self:getBuildNum(buildKey) > 0 then
        return true
    end
    if self:getBuildSetUpNum(buildKey) > 0 then
        return true
    end
    return false
end

function warLandVoApi:getForbidPosTb()
    if self.forbidPosTb == nil then
        self.forbidPosTb = {}
        local warLandForbidPos = require "luascript/script/game/gamemodel/warLand/warLandForbidPos"
        if warLandForbidPos then
            for k, v in pairs(warLandForbidPos) do
                local gridId = self:xyToNumber(v.x, v.y)
                self.forbidPosTb[tostring(gridId)] = {x=v.x, y=v.y}
            end
        end
    end
    return self.forbidPosTb
end

-- 矩阵坐标 检测该格子是否禁用
function warLandVoApi:checkGridIsForbid(x,y)
    local tb = warLandVoApi:getForbidPosTb()
    local gridId = self:xyToNumber(x, y)
    if tb and tb[tostring(gridId)] then
        local vo = tb[tostring(gridId)]
        if vo.x == x and vo.y == y then
            return true
        end
    end
    return false
end

function warLandVoApi:getLotteryPercentList()
	local bRet = {}
	local function produceHandler(prop, percent, titltId)
		local list = FormatItem(prop, nil, true)
		for k, v in pairs(list) do
			local vo = {v, percent[k]}
			if k == 1 then
				vo[3] = "warLand_title"..titltId
			end
			table.insert(bRet, vo)
		end
	end
	-- 每个奖池 第一行 有一个小标题, 按idx取文字
	produceHandler(self:getCfg("p1"), self:getCfg("p1Rate"), 1)
    produceHandler(self:getCfg("p2"), self:getCfg("p2Rate"), 2)
    produceHandler(self:getCfg("p3"), self:getCfg("p3Rate"), 3)
    produceHandler(self:getCfg("p4"), self:getCfg("p4Rate"), 4)
	return bRet
end

function warLandVoApi:getBuildResetKeyAndNum(buildKey)
    local buildCfg = self:getBuildCfg(buildKey)
    local cfg = self:getCfg("buildList")
    local bRet1, bRet2 = nil, 0
    for k, v in pairs(cfg) do
        if v.t == buildCfg.t and v.l < buildCfg.l then
            local item = FormatItem(v.c, nil, true)[1]
            if v.l == 1 then
                bRet1 = k
            end
            bRet2 = bRet2 + item.num
        end
    end
    return bRet1, bRet2
end