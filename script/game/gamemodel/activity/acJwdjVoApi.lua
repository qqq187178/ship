acJwdjVoApi = {
}

function acJwdjVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("jwdj")
    return self.vo
end

function acJwdjVoApi:updateData(data)
    local vo = self:getAcVo()
    if vo and vo.updateData then
        vo:updateData(data)
    end
    activityVoApi:updateShowState(vo)
end

function acJwdjVoApi:isOpen()
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acJwdjVoApi:main(layerNum)
    local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

     local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jwdj then
            if sData.data.jwdj then
                acJwdjVoApi:updateData(sData.data.jwdj)
            end
			require "luascript/script/game/scene/gamedialog/activityAndNote/acJwdjDialog"
            local openDialog = acJwdjDialog:new()
            local acTitle = getlocal('activity_jwdj_title_v1')
            local tabTb = {}
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum, nil, nil, 1)
            sceneGame:addChild(vd, layerNum + 1)
		end
	end
	socketHelper:jwdj_get(realSwitchSubTab)
end

function acJwdjVoApi:isFree()
    local vo = self:getAcVo()
    if not vo or not vo.t or tonumber(vo.t) == 0 then
        return true
    end
    return not G_isToday(vo.t)
end

function acJwdjVoApi:getAcCfg(key)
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

function acJwdjVoApi:getProNum(key)
    local vo = self:getAcVo()
    if vo and key and vo[key] then
        return vo[key]
    end
    return 0
end

function acJwdjVoApi:getGemCost()
    return tonumber(self:getAcCfg("gem")) or 0
end

function acJwdjVoApi:getDrawNums()
    return self:getAcCfg("drawNum") or {1, 5}
end

-- 是不是领奖期
function acJwdjVoApi:isRewardTime(showTips)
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
function acJwdjVoApi:canReward()
    return false
end

-- 获取活动图标
function acJwdjVoApi:getAcIconSp()
    local vo = self:getAcVo()
    local picStr = "ac_jwdj_icon_v1.png"
    return CCSprite:createWithSpriteFrameName(picStr)
end

-- 跳过动画标记
function acJwdjVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "jwdj_jump" .. zoneId .. "@" .. uid 
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acJwdjVoApi:getJumpFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "jwdj_jump" .. zoneId .. "@" .. uid 
    local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

function acJwdjVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJwdjLogSD"
        local td=acJwdjLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_dxwj_record"), width=530, height=650, logList=list, cellTitle="ac_jwdj_logTitle"}
        td:init(params)
    end
	self:getLog(showDialog)
end

-- 奖励预览弹板
function acJwdjVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJwdjRewardSD"

    local td = acJwdjRewardSD:new()

    local rewardList = {}
    local titleTb = {}
    local addDescTb = {}
    local arr = {"p1","p2"}
    
    for i=1,2 do
        local rd =  FormatItem(self.vo.acCfg[arr[i]], true, true)
        table.insert(rewardList, rd)
        table.insert(titleTb, getlocal("ac_jwdj_rd_title"..i))
    end
	
    local initData = {
        layerNum = layerNum + 1,
		width = 550,
		height = 644,
        titleStr = getlocal("singIn_showTitle1"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb,
        addDescTb = addDescTb,
        noFormatR = true,
    }
    td:init(initData)
end

-- 抽奖记录
function acJwdjVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            local logData = sData.data.log or sData.data.report
            if logData and callback then
                callback(logData)
            end
		end
	end
	socketHelper:jwdj_getlog(reqCallBack)
end

function acJwdjVoApi:clear()
end
