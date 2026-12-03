local crazytankMineVo = require "luascript/script/game/gamemodel/crazytank/crazytankMineVo"
crazytankMineVoApi = {
    props = {},     --挖矿系统道具
}

--获取Vo
function crazytankMineVoApi:getVo()
	if not self._vo then
		self._vo = crazytankMineVo:create()
	end
	return self._vo
end

--获取配置表
function crazytankMineVoApi:getCfg()
    return G_requireLua("config/gameconfig/crazywk")
end

--打开主界面
function crazytankMineVoApi:main(layerNum)
    self:get(function()
        require "luascript/script/componet/LabelTTFWithOutline"
	    require "luascript/script/componet/LabelTTFWrapWithOutline"
        local crazytankMineDialog = G_requireLua("game/scene/gamedialog/crazytank/mine/crazytankMineDialog")
        local td = crazytankMineDialog:new(layerNum)
        local titleStr = getlocal("crazywk_title")
        local tabTitleTb = {}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), 
                CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTitleTb, nil, nil, titleStr, true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end)
end

--刷新
function crazytankMineVoApi:get(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.crazywk)
            vo:updateSpecialData(sData.data.crazytank) --挖矿道具
            if callback then
                callback()
            end 
        end
    end
    socketHelper:sendReq("crazytank.wk.entry",{ },requestCallback)
end

--获得系统道具
function crazytankMineVoApi:getPropNum(pid)
    local vo = self:getVo()
    if vo.props and vo.props[pid] then
        return vo.props[pid] or 0
    end
    return 0
end

--使用工具
-- _t:道具类型 1镐头，2炸弹，3钻头
-- row 行 --当前页面的行
-- col 列
function crazytankMineVoApi:tool(_t, row, col, callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.crazywk)
            vo:updateSpecialData(sData.data.crazytank) --挖矿道具
            -- crazytankVoApi:formatData(sData.data.crazytank)
            if sData.data.shipFormation then   --更新编制系统的道具
                shipFormationVoApi:initData(sData.data)
            end
            if callback then
                callback(sData.data.reward)
            end 
        end
    end
    socketHelper:sendReq("crazytank.wk.tool",{ t = _t, k = row, v = col },requestCallback)
end

--买镐头
function crazytankMineVoApi:buyPickaxe( callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.crazywk)
            vo:updateSpecialData(sData.data.crazytank) --挖矿道具
            -- crazytankVoApi:formatData(sData.data.crazytank)
            
            if callback then
                callback()
            end 
        end
    end
    socketHelper:sendReq("crazytank.wk.gtbuy",{},requestCallback)
end

--获取地图信息
function crazytankMineVoApi:getMapData()
    local currentDepth = self:getCurrentDepth() --当前深度
    local vo = self:getVo()
    local map = vo.map or {}
    local needMap = {} --只需要当前屏和下一屏数据
    --一个页面7行
    local beginRow = nil
    local endRow = nil
    if currentDepth < 6 then
        beginRow = 1
        endRow = 14
    else
        beginRow = currentDepth - 5
        endRow = currentDepth + 7 
    end

    local realBegin = beginRow
    for row = 1, 14 do
        if map[row] then
            local rowData = {}
                  rowData.realRow = realBegin --实际行数
                  rowData.map = G_clone(map[row])
            table.insert(needMap, rowData)
            realBegin = realBegin + 1
        end
    end

    local currentPageBegin = beginRow --当前页面开始行
    local currentPageEnd = beginRow + 6 --当前页面结束行

    -- dump(needMap, "needMap ===> ", 10)

    return needMap, currentPageBegin, currentPageEnd
end

--获取当前深度
function crazytankMineVoApi:getCurrentDepth()
    local vo = self:getVo()
    local currentDepth = vo.s or 1   
    if currentDepth == 0 then
        currentDepth = 1
    end 
    return currentDepth
end

--买镐头的数据
function crazytankMineVoApi:getBuyPayData()
    local vo = self:getVo()
    local cfg = self:getCfg()
    local sBuyData = vo.g or {}
    local buyNum = sBuyData.s or 0 --已购买次数
    local mtz = cfg.mtz
    local maxBuyNum = SizeOfTable(mtz) --最大购买次数
    local payNum = mtz[buyNum + 1] or 0 --需要支付军费
    local getNum = cfg.mt --获得镐头数
    return buyNum, payNum, maxBuyNum, getNum
end

function crazytankMineVoApi:getStoneAdd()
    local vo = self:getVo()
    local result = {}
    local bf = vo.bf or {}
    if next(bf) then
        for k, v in pairs(bf) do
            for attN, attV in pairs(v) do
                result[attN] = (result[attN] or 0) + attV
            end
        end
    end

    return result
end

--获取镐头倒计时
function crazytankMineVoApi:getGTLeftTime()
    local vo = self:getVo()
    local cfg = self:getCfg()
    local gtr = cfg.gtr --应该加个BUFF

    local drValue = self:getStoneAdd().dr or 0

    -- vip加的速度
    local vipAddAttr = playerVoApi:getVipAddAttrForFleet()
    local vipAddSpeed = 0
    if vipAddAttr and vipAddAttr.pickaxeCom then
        vipAddSpeed = vipAddAttr.pickaxeCom or 0
    end

    if drValue > 0 or vipAddSpeed > 0 then
        gtr = math.ceil((gtr / ( 1 + drValue + vipAddSpeed))) 
    end


    local leftTime = (vo.gj or base.serverTime) + gtr - base.serverTime
    local timeStr = getlocal("ac_mining_time", {G_formatActiveDate(leftTime) , 1 })  
    return timeStr, leftTime
end

function crazytankMineVoApi:openGiftDialog(layerNum)
    local crazytankMineGiftDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankMineGiftDialog"
    crazytankMineGiftDialog:create(layerNum)
end


function crazytankMineVoApi:buyGift( id, callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.crazywk)
            vo:updateSpecialData(sData.data.crazytank) --挖矿道具
            -- crazytankVoApi:formatData(sData.data.crazytank)
            
            --飘奖励 
            if sData.data.reward and next(sData.data.reward) then 
                FormatItem2(sData.data.reward, false, true)
            end

            if callback then
                callback()
            end 
        end
    end
    socketHelper:sendReq("crazytank.wk.buy",{id = id},requestCallback)
end

function crazytankMineVoApi:getMineFirstGiftData()
    local cfg = crazytankVoApi:getActivityCfg()
    local vo = self:getVo()

    local lb = vo.lb or {} --是否购买

    local buyNum = 0
    local wkgf = G_clone(cfg.wkgf)
    for _, info in ipairs(wkgf) do
        info.rewardList = FormatItem(info.r)
        local isBuy = false
        local sID = "i" .. info.id
        if lb[sID] and lb[sID] == 1 then
            isBuy = true
            buyNum = buyNum + 1
        end
        info.isBuy = isBuy
    end

    local allBuy = false --全都买过？
    if buyNum >= SizeOfTable(cfg.wkgf) then
        allBuy = true
    end

    return wkgf, allBuy
end

function crazytankMineVoApi:getPickaxeMax()
    local max = self:getCfg().gt
    local vo = self:getVo()
    local dlValue = self:getStoneAdd().dl or 0
    max = max + dlValue

    return max
end

function crazytankMineVoApi:openStudyDialog(layerNum,closeCallBack)
    local params = {}
    params.layerNum = layerNum + 1
    params.titleStr = getlocal("crazytank_mine_study")
    params.width = 550
    params.height = 780

    params.dataTb = {
        useCallFunc = closeCallBack
    }

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankStudySD"
    local td = crazytankStudySD:new()
    local initData = {isCrazyTank = true,layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankMineVoApi:getStudyCfg()
    if self.studyCfg == nil then
        self.studyCfg = G_clone(crazytankMineVoApi:getCfg().tree)
        for k, v in pairs(self.studyCfg) do
            if v.next then
                for kk, vv in pairs(v.next) do
                    if self.studyCfg[vv].last == nil then
                        self.studyCfg[vv].last = {}
                    end
                    table.insert(self.studyCfg[vv].last,v.id)
                end
            end
        end
	end
	return self.studyCfg
end

function crazytankMineVoApi:getSkillUnlockStateByID(skillID,type) --0未解锁 1已解锁
    local studyData = self:getVo().studyData
    local cfg = self:getStudyCfg()
    if type == "tree" then
        if cfg[skillID].last then
            for k, v in pairs(cfg[skillID].last) do
                if self:getSkillLevelByID(v,"tree") < cfg[skillID].unlock then
                    return 0
                end
            end
            return 1
        else
            return 1
        end
    elseif type == "skill" then
        local skillCfg = self:getCfg().region
        local levelSum = 0
        for k, v in pairs(cfg) do
            if v.group == skillID then
                levelSum = levelSum + self:getSkillLevelByID(v.id,"tree")
            end
        end
        if levelSum >= skillCfg[skillID].unlock then
            return 1
        end
        return 0,levelSum
    end
    return 0
end

function crazytankMineVoApi:getSkillLevelByID(skillID,type,vo) --等级从0开始
    local studyData = nil
    if vo then
        studyData = vo.studyData
    else
        studyData = self:getVo().studyData
    end
    
    local cfg = self:getStudyCfg()
    if studyData then
        if type == "tree" and studyData.tr then
            for k, v in pairs(studyData.tr) do
                for kk, vv in pairs(v) do
                    if kk == "i"..skillID then
                        return vv
                    end
                end
            end
        elseif type == "skill" then
            if studyData["q"..skillID] then
                return studyData["q"..skillID]
            end
        end
    end

    return 0
end

function crazytankMineVoApi:getSkillStudyState(skillID,type) --0未解锁或已满级,1可升级但资源不足，2可升级且资源足够，3在升级中，4 已满级
    local studyData = self:getVo().studyData
    local cfg = self:getStudyCfg()
    local skillCfg
    local unlock = self:getSkillUnlockStateByID(skillID,type)
    local skillLv = self:getSkillLevelByID(skillID,type)
    if type == "tree" then
        skillCfg = cfg[skillID]
        if unlock == 0 then
            return 0
        elseif skillLv >= #skillCfg.costnum then
            return 4
        elseif unlock == 1 then
            if studyData.tm and studyData.tm["t"..skillID] and base.serverTime < studyData.tm["t"..skillID] then
                return 3
            else
                if crazytankVoApi:getPropNum(skillCfg.cost) < skillCfg.costnum[skillLv+1] then
                    return 1
                else
                    return 2
                end
            end
        end
    elseif type == "skill" then
        skillCfg = self:getCfg().region[skillID]
        if unlock == 0 then
            return 0
        elseif unlock == 1 then
            if studyData["t"..skillID] then
                return 3 --区域技能在洗练中返回3
            end
            if skillLv < #skillCfg.costnum[1] then
                for k,v in pairs(skillCfg.cost) do
                    if crazytankVoApi:getPropNum(v) < skillCfg.costnum[k][skillLv + 1] then
                        return 1
                    end
                end
                return 2
            else
                return 4
            end
        end
    end
    return 0
end

function crazytankMineVoApi:getSkillTypeByID(skillID) --区域技能的显示图标 0buff1anti
    return 0
end

function crazytankMineVoApi:getSkillNameAndColor(skillID, type)
    if type == "tree" then --技能树技能
        local skillCfg = self:getCfg().tree[skillID]
        local name = getlocal(string.format("crazytank_propertyname_%s", skillCfg.buff))
        -- local rastr = getlocal(string.format("crazytank_equip_color%d", tonumber(skillCfg.ra)))
        -- name = getlocal("crazytank_mine_skillName", {name, rastr})

        return name, crazytankVoApi.ecolor[skillCfg.ra]
    elseif type == "skill" then --区域技能
        local skillCfg = self:getCfg().region[skillID]
        local ntype = 2
        local randsx = {"bs","ca","da","dg","cr","vt"}
        if G_table_contains(randsx, skillCfg.randsx[1]) then
            ntype = 1
        end
        local name = getlocal(string.format("crazytank_minearea_skillName%d", ntype))
        -- local rastr = getlocal(string.format("crazytank_equip_color%d", tonumber(skillCfg.ra)))
        -- name = getlocal("crazytank_mine_skillName", {name, rastr})

        return name, crazytankVoApi.ecolor[skillCfg.ra]
    end
    return "", G_ColorWhite
end

function crazytankMineVoApi:getAddAttTb() --返回属性加成
    local studyData = self:getVo().studyData
    local result = {}
    if studyData then
        if studyData.qbf then
            for k, v in pairs(studyData.qbf) do
                for attN, attV in pairs(v) do
                    result[attN] = (result[attN] or 0) + attV
                end
            end
        end
        if studyData.bf then
            for k, v in pairs(studyData.bf) do
                for attN, attV in pairs(v) do
                    result[attN] = (result[attN] or 0) + attV
                end
            end
        end
    end
    return result
end

--技能研究所需要的时间
function crazytankMineVoApi:getSkillStudyCostTime(skillID, level)
    local buffAdd = self:getAddAttTb()["td"] or 0
    local skillCfg = self:getCfg().tree[skillID]
    if skillCfg and skillCfg.time[level + 1] then
        local time = math.floor(skillCfg.time[level + 1] / (1 + buffAdd))
        
        return time
    end

    return 9999999
end

--正在研究的技能
function crazytankMineVoApi:getUnderStudySkillID()
    local studyData = self:getVo().studyData
    if studyData and studyData.tm and type(studyData.tm) == "table" then
        for k, v in pairs(studyData.tm) do
            if v and tonumber(v) > base.serverTime then
                local skillID = tonumber(RemoveFirstChar(k))
                self:saveUnderStudySkill(skillID, v)
                return skillID
            end
        end
    end
    return nil
end

--技能研究时保存一下最新一次正在研究的技能信息
function crazytankMineVoApi:saveUnderStudySkill(skillID, studyEt)
    CCUserDefault:sharedUserDefault():setStringForKey("crazytank.mineskill.study", string.format("%d-%d", tonumber(skillID), tonumber(studyEt)))
    CCUserDefault:sharedUserDefault():flush()
end

--检测是否有已经完成研究的技能
function crazytankMineVoApi:checkHasSkillStudyFinished()
    local str = CCUserDefault:sharedUserDefault():getStringForKey("crazytank.mineskill.study")
    if str and str ~= "" then
        local arr = Split(str, "-")
        if arr and next(arr) then
            local skillID = tonumber(arr[1] or 0)
            local studyEt = tonumber(arr[2] or 0)
            if skillID > 0 and studyEt > 0 and base.serverTime >= studyEt then
                return true, skillID
            end
        end
    end

    return false
end

--是否显示研究完成的技能详情弹板
function crazytankMineVoApi:checkSkillStudyFinishedShow(layerNum)
    local flag, skillID = self:checkHasSkillStudyFinished()
    if flag == true then
        self:showSkillStudyFinishedLayer(skillID, layerNum)
        self:saveUnderStudySkill(0, 0)
    end
end

--判断区域是否解锁
function crazytankMineVoApi:isGroupUnlock(groupId, vo)
    --第一区域默认解锁
    if groupId == 1 then
        return true
    end

    local region = self:getCfg().region
    local beforeGroup = region[groupId - 1]
    local skillLv = self:getSkillLevelByID(groupId - 1, "skill", vo)
    if skillLv >= beforeGroup.deblock then
        return true
    end

    return false, beforeGroup.deblock, groupId - 1
end

function crazytankMineVoApi:isSwitchOpen()
    if base.ctwj == 1 then
        return true
    end
    return false
end

--获取区域技能属性总额上限
--属性上限=upper（根据区域技能读表，upper字段）*x
--x=（refp系数1+钻石总花费/refp系数2）（最大最小为1,0
function crazytankMineVoApi:getRegionSkillAttributeUpper(regionId)
    local skillLv = self:getSkillLevelByID(regionId, "skill")
    if skillLv == 0 then
        return 0
    end

    local cfg = self:getCfg()
    
    local upper = cfg.ref[regionId].upper[skillLv]
    
    return upper
end

function crazytankMineVoApi:getCurUnlockGroupAndQuality(vo)
    local regionId, quality = 1, 1
    local region = self:getCfg().region
    for k, v in pairs(region) do
        if not self:isGroupUnlock(k, vo) then
            do break end
        end
        regionId = k
        quality = v.ra
    end
    return regionId, quality
end

function crazytankMineVoApi:showMineAttrsDialog(layerNum, vo)
    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
    crazytankSmallDialog:showMineAttrsDialog(layerNum, vo)
end

function crazytankMineVoApi:showSkillStudyFinishedLayer(skillID, layerNum)
    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
    crazytankSmallDialog:showSkillStudyFinishedLayer(skillID, layerNum)
end

--是否有技能可升级或研究
function crazytankMineVoApi:isHasSkillCanStudyOrUpgrade()
    local skillID = crazytankMineVoApi:getUnderStudySkillID()
    if skillID then
        return false
    end

    local status = 0

    local region = self:getCfg().region
    for k, v in pairs(region) do
        status = self:getSkillStudyState(k, "skill")
        if status == 2 then
            return true
        end
    end

    local tree = self:getCfg().tree
    for k, v in pairs(tree) do
        status = self:getSkillStudyState(k, "tree")
        if status == 2 then
            return true
        end
    end

    return false
end

function crazytankMineVoApi:clear()
    self._vo = nil
end

--层数奖励
function crazytankMineVoApi:getLayerReward()
    local vo = self:getVo()
    local cfg = self:getCfg()
    local layerre = cfg.layerre
    local currentDepth = self:getCurrentDepth() --当前深度
    local currentHaveGet = vo.r or -1

    local rewardLayer = 0
    local canGet = {} 
    local willGet = nil
    local flag = false
    for index, item in ipairs(layerre) do
        if currentDepth >= item.layer then
            local nextItem = layerre[index + 1]
            if nextItem then
                while( rewardLayer < nextItem.layer) do
                    rewardLayer = rewardLayer + item.cost

                    if currentDepth >= rewardLayer then 
                        if currentHaveGet < rewardLayer then
                            local info = {}
                                  info.layer = rewardLayer
                                  info.reward = FormatItem(item.re, nil, true)
                            table.insert(canGet, info)
                        end
                    else
                        willGet = {}
                        willGet.layer = rewardLayer
                        willGet.reward = FormatItem(item.re, nil, true)

                        flag = true
                        break
                    end
                end
            else
                while(currentDepth >= rewardLayer) do
                    rewardLayer = rewardLayer + item.cost

                    if currentDepth >= rewardLayer then 
                        if rewardLayer > currentHaveGet then
                            local info = {}
                                  info.layer = rewardLayer
                                  info.reward = FormatItem(item.re, nil, true)
                            table.insert(canGet, info)
                        else
                            willGet = {}
                            willGet.layer = rewardLayer
                            willGet.reward = FormatItem(item.re, nil, true)
                            flag = true
                            break                            
                        end
                    else
                        willGet = {}
                        willGet.layer = rewardLayer
                        willGet.reward = FormatItem(item.re, nil, true)
                        flag = true
                        break
                    end
                end
            end

            if flag then
                break
            end
        else         
            break
        end
    end

    -- dump(willGet, "willGet ====> ", 10)

    return canGet, willGet
end

function crazytankMineVoApi:draw(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.crazywk)
            vo:updateSpecialData(sData.data.crazytank) --挖矿道具
            -- crazytankVoApi:formatData(sData.data.crazytank)
            
            if callback then
                callback(sData.data.reward)
            end 
        end
    end
    socketHelper:sendReq("crazytank.wk.draw",{},requestCallback)
end

function crazytankMineVoApi:setStudyDialogIsShow(flag)
    self.studyDialogIsShow = flag
end

function crazytankMineVoApi:isStudyDialogShow()
    return self.studyDialogIsShow
end
return crazytankMineVoApi