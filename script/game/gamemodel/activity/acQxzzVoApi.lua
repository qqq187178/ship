acQxzzVoApi = {
    rankNum = -1,
}

function acQxzzVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("qxzz")
    return self.vo
end

function acQxzzVoApi:updateData(data)
    local vo = self:getAcVo()
    if vo and vo.updateData then
        vo:updateData(data)
    end
    activityVoApi:updateShowState(vo)
end

function acQxzzVoApi:isOpen()
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acQxzzVoApi:main(layerNum)
    local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzDialog"
    local openDialog = acQxzzDialog:new()
    local acTitle = getlocal('activity_qxzz_title')
    local tabTb = {getlocal("ac_qxzz_tab1_v1"), getlocal("ac_qxzz_tab2_v1")}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum, nil, nil, 1)
    sceneGame:addChild(vd, layerNum + 1)
end

function acQxzzVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.b and vo.b[1] then
        isToday = G_isToday(vo.b[1])
    end
    return isToday
end

function acQxzzVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

-- 获取外观版本
function acQxzzVoApi:getAppear()
    local appearValue = 1
    local vo = self:getAcVo()
    if vo and vo.appear then
        appearValue = vo.appear
    end
    return appearValue
end

-- ==================== 零件相关方法 ====================

-- 获取某种零件的数量 (partId: 1-5 对应 p1-p5)
function acQxzzVoApi:getPartNum(key)
    local vo = self:getAcVo()
    if vo then
        return vo[key] or 0
    end
    return 0
end

-- 获取零件积分 (从配置的 comScore 数组获取)
function acQxzzVoApi:getPartScore(partId)
    local comScore = self:getAcCfg("comScore")
    if comScore and comScore[partId] then
        return comScore[partId]
    end
    return 10  -- 默认值
end

-- 获取当前积分
function acQxzzVoApi:getScore()
    local vo = self:getAcVo()
    return vo and vo.score or 0
end

-- ==================== 枪械相关方法 ====================

-- 获取枪械配置列表 (weaponList 格式: {w1={q=1,s=100,p={...}}, w2={...}, ...})
function acQxzzVoApi:getWeaponList()
    return self:getAcCfg("weaponList") or {}
end

-- 获取单个枪械配置 (weaponId 格式: "w8")
function acQxzzVoApi:getWeaponCfg(weaponId)
    local weaponList = self:getWeaponList()
    if weaponList and weaponList[weaponId] then
        return weaponList[weaponId]
    end
    return nil
end

function acQxzzVoApi:getWeaponNameAndScore(weaponId)
    local name = getlocal("ac_qxzz_name_" .. weaponId)
    local cfg = self:getWeaponCfg(weaponId)
    if cfg then
        return name, cfg.s
    end
    return nil
end

-- 获取当前展示的3把枪械 (从后端 vo.weapon 获取，格式: {"w8","w19","w18"})
function acQxzzVoApi:getShowWeapons()
    local vo = self:getAcVo()
    if vo and vo.weapon then
        return vo.weapon
    end
    return {}
end

-- 解析武器所需零件 (从配置的 p 字段解析)
-- 配置格式: p={qxzz={{p2=3,index=1},{p4=3,index=2},{p5=3,index=3}}}
-- 返回格式: {{partId=2, num=3}, {partId=4, num=3}, {partId=5, num=3}}
function acQxzzVoApi:parseWeaponParts(weaponId)
    local weaponCfg = self:getWeaponCfg(weaponId)
    if not weaponCfg then return {} end
    local rd = FormatItem(weaponCfg.p,nil,true)
    return rd
end

-- 检查是否可以组装某把枪械
function acQxzzVoApi:canAssembleWeapon(weaponId)
    local parts = self:parseWeaponParts(weaponId)
    if #parts == 0 then return false end

    for _, partReq in ipairs(parts) do
        local curNum = self:getPartNum(partReq.key)
        if curNum < partReq.num then
            return false
        end
    end
    return true
end

-- ==================== 抽奖相关方法 ====================

-- 检查今日是否有免费抽奖次数
function acQxzzVoApi:hasFreeDrawToday()
    local vo = self:getAcVo()
    if not vo then return false end

    local freeLimit = self:getAcCfg("freeTime") or 1
    local freeUsed = vo.f or 0

    return freeUsed < freeLimit
end

-- 获取今日剩余免费次数
function acQxzzVoApi:getFreeDraw()
    local vo = self:getAcVo()
    if not vo then return 0 end

    local freeLimit = self:getAcCfg("freeTime") or 1
    local freeUsed = vo.f or 0

    return math.max(0, freeLimit - freeUsed)
end

function acQxzzVoApi:isShowHS()
	local isSHow = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < (86400*2)) then
		isSHow = true
	end
    if self:isRewardTime() then
        isSHow = false
    end
	return isSHow
end

-- 获取抽奖消耗
function acQxzzVoApi:getDrawCost(isOne)
    if isOne then
        if self:hasFreeDrawToday() then
            return 0  -- 免费
        end
        return self:getAcCfg("gem") or 20
    else
        return self:getAcCfg("fGem") or 90
    end
end

-- 获取刷新消耗
function acQxzzVoApi:getRefreshCost()
    return self:getAcCfg("reGem") or 30
end

-- 是不是领奖期
function acQxzzVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- ==================== 其他辅助方法 ====================

-- 检查是否有可领取的奖励
function acQxzzVoApi:canReward()
    return false
end

-- 获取活动图标
function acQxzzVoApi:getAcIconSp()
    local vo = self:getAcVo()
    local picStr = "ac_qxzz_icon.png"
    return CCSprite:createWithSpriteFrameName(picStr)
end

-- 跳过动画标记
function acQxzzVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = zoneId .. "@" .. uid .. "@" .. "qxzz_jump"
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acQxzzVoApi:getJumpFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = zoneId .. "@" .. uid .. "@" .. "qxzz_jump"
    local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

function acQxzzVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzLotteryLogSD"
        local td=acQxzzLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

function acQxzzVoApi:requestLotteryLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.report)
            end
        end
    end
    socketHelper:qxzz_log(requestCallBack)
end

-- 排行榜数据
function acQxzzVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rlist then
                -- for k, v in pairs(sData.data.rlist) do
                --     if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
                --         self.rankNum = k
                --     end
                -- end
                if callback then
                    callback(sData.data.rlist)
                end
            end
		end
	end
	socketHelper:qxzz_getrank(realSwitchSubTab)
end

-- 奖励预览弹板
function acQxzzVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzRewardSD"
    local td = acQxzzRewardSD:new()

    local rewardList = {}
    local titleTb = {}
    local arr = {2,1,3}
    for i=1,3 do
        local rd =  FormatItem(self.vo.acCfg["p"..arr[i]], true, true)
        table.insert(rewardList, rd)
        table.insert(titleTb, getlocal("ac_qxzz_rd_title" .. i))
    end
	
    local initData = {
        layerNum = layerNum + 1,
		width = 550,
		height = 735,
        titleStr = getlocal("ac_ryml_tab1"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb,
        noFormatR = true,
    }
    td:init(initData)
end

-- 回收弹板
function acQxzzVoApi:showRecycleDialog(layerNum,callback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzRecycleSD"
    local td = acQxzzRecycleSD:new()
    local initData = {
        layerNum = layerNum + 1,
		width = 544,
		height = 804,
        titleStr = getlocal("ac_qxzz_btn_ljhs"),
        noTouch = true,
        dataTb = {
            callback = callback
       }
    }
    td:init(initData)
end

function acQxzzVoApi:getRecycleList()
    local list = {}
    local comScore = self:getAcCfg("comScore") or {10,15,20,25,30}
    local rd = FormatItem(self.vo.acCfg["p3"], true, true) or {}
    -- 遍历 p1-p5 零件
    for k,v in pairs(rd) do
        local key = v.key
        local num = self:getPartNum(key)
        -- 只返回数量大于0的零件
        if num > 0 then
            table.insert(list, {
                key = key,           -- 零件key: p1, p2, p3, p4, p5
                partId = k,          -- 零件ID: 1-5
                num = num,           -- 拥有数量
                score = comScore[k] or 10,  -- 单个零件积分
                rd = v,
            })
        end
    end
    return list
end

function acQxzzVoApi:getPropList()
    local rd = FormatItem(self.vo.acCfg["p3"], true, true) or {}
    return rd
end

-- 领排行奖励
function acQxzzVoApi:getRankReward(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data and sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.qxzz then
				self:updateData(sData.data.qxzz)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:qxzz_receive(requestCallBack)
end