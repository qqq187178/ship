
-- 间谍系统
require "luascript/script/config/gameconfig/spyInquiryCfg"
spyVoApi={
    props = nil,
    spyidx = nil,
    spystats = nil,
    info = nil,
    skill = nil,
    boxinfo = nil,
    searchnum = nil,
}

-- 清理数据
function spyVoApi:clear()
    self.props = nil
    self.spyidx = nil
    self.spystats = nil
    self.info = nil
    self.skill = nil
    self.boxinfo = nil
    self.searchnum = nil
    self.unionBox = nil
    self.rboxnum = nil
end

-- 格式化后端数据
function spyVoApi:formatData(data)
    if data then
        -- 系统道具
        if data.mstore then
            self.props = data.mstore
        end
        -- 已使用道具，可抓捕的间谍id
        if data.spyidx then
            self.spyidx = data.spyidx
        end
        -- 当前间谍抓捕时间
        if data.spystats then
            self.spystats = data.spystats
        end
        -- 间谍数据
        if data.info then -- {spy1={}, spy2={}}
            self.info = data.info
        end

        -- 技能数据
        if data.skill then -- {s1={},……}
            self.skill = data.skill
        end

        -- 宝箱数据
        if data.boxinfo then
            self.boxinfo = data.boxinfo
        end

        -- 已经寻宝次数
        if data.searchnum then
            self.searchnum = data.searchnum
        end

        -- 军团分享宝箱数据
        if data.unionBox then
            self.unionBox = data.unionBox
        end

        -- 已经领取联盟宝箱次数
        if data.rboxnum then
            self.rboxnum = data.rboxnum
        end
        
        -- 已经领过的宝箱key
        if data.rbox then
            self.rbox = data.rbox
        end
    end
end

-- 开关状态
function spyVoApi:getSwitch()
    return G_checkSwitchOpen("spySwitch")
end

-- 配置
function spyVoApi:getCfg(key)
    if key then
        return spyInquiryCfg[key]
    else
        return spyInquiryCfg
    end
end

-- 等级限制
function spyVoApi:getPermitLevel()
	local permitLevel = self:getCfg("levelLimit") or 1
	return permitLevel
end

function spyVoApi:isOpen(showTips)
    if self:getSwitch() == false then
        if showTips == true then
            G_showTipsDialog(getlocal("resourceWar_lb4"))
        end
        return false
    end

    local lvLimit = self:getPermitLevel()
    if playerVoApi:getPlayerLevel() < lvLimit then -- 等级不够
        if showTips == true then
            G_showTipsDialog(getlocal("joinNeedLv",{lvLimit}))
        end
        return false
    end
    return true
end

----------------------- 界面 -----------------------
-- 主界面
function spyVoApi:showMainDialog(layerNum)
    if self:isOpen(true) == false then
        do return end
    end

    local function realShow()
        require "luascript/script/game/scene/gamedialog/spy/spyMainDialog"
        local td=spyMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("spy_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
	end
    self:initData(realShow)
end

-- 属性总览界面
function spyVoApi:showTotalAttSD(layerNum,totalPower,attList)
    require "luascript/script/game/scene/gamedialog/spy/spyTotalAttSD"
    local td = spyTotalAttSD:new()
    local titleStr = attList == nil and getlocal("spy_attTitle1") or getlocal("spy_attTitle2")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 510, noTouch=true, totalPower=totalPower, attList=attList}
    td:init(params)
end

-- 间谍技能使用弹板
function spyVoApi:showSpySkillSD(layerNum, skillId)
    require "luascript/script/game/scene/gamedialog/spy/spySkillListSD"
    local td = spySkillListSD:new()
    local titleStr = getlocal("spy_skill_title")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 525, noTouch=true, selectSkillId=skillId, needRefresh=true}
    td:init(params)
end

-- 审讯界面
function spyVoApi:showSXDialog(layerNum, spyIdx)
    require "luascript/script/game/scene/gamedialog/spy/spySXDialog"
    local td=spySXDialog:new(spyIdx)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("spy_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 升级、洗练界面
function spyVoApi:showSpyTrainDiaog(spyIdx, layerNum)
    require "luascript/script/game/scene/gamedialog/spy/spyTrainDialog"
    local td=spyTrainDialog:new(spyIdx)
    local tabTb = {getlocal("spy_train_tab1"), getlocal("spy_train_tab2")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("spy_train_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 情报or间谍小界面（卫星情报战用）
function spyVoApi:showInfoStationSD(layerNum,parent,spyIdx,infoIdx)
    require "luascript/script/game/scene/gamedialog/spy/spyInfoStationSD"
    local td = spyInfoStationSD:new()
    local bgPic,height,titleStr
    if spyIdx then
        local cfg = self:getSpyCfg(spyIdx)
        bgPic = "infoStation_pb"..(cfg.quality+1)..".png"
        height = 300
        titleStr = getlocal("spy_main_catch")
    else
        local infoData = self:getBoxInfoData(infoIdx)
        local cfg = self:getCfg("box")[infoData[1]]
        bgPic = "infoStation_pb"..(cfg.boxcolor+1)..".png"
        height = 400
        titleStr = getlocal("spy_main_find")
    end
    local initData = {layerNum = layerNum, parent=parent, titleStr=titleStr, width = 460, height = height, bkg=bgPic, bkgRect=CCRect(460, 50, 1, 1), spyIdx=spyIdx,infoIdx=infoIdx,needRefresh=true}
    td:init(initData)
end

-- 情报点派遣 选择间谍
function spyVoApi:showSelectSpySD(layerNum,parent,infoIdx,cb)
    require "luascript/script/game/scene/gamedialog/spy/spyDispatchSelectSD"
    local td = spyDispatchSelectSD:new()
    local titleStr = getlocal("spy_dispatch_select")
    local params = {layerNum = layerNum, parent=parent, titleStr = titleStr, width = 540, height = 710, noTouch=true, infoIdx=infoIdx, operateCb=cb}
    td:init(params)
end

-- 情报点 联盟宝箱
function spyVoApi:showAllianceBoxSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/spy/spyAllianceBoxSD"
    local td = spyAllianceBoxSD:new()
    local titleStr = getlocal("spy_allianceBox")
    local params = {layerNum = layerNum, parent=parent, titleStr = titleStr, width = 530, height = 530, noTouch=true}
    td:init(params)
end

-- 情报点 联盟宝箱领取日志
function spyVoApi:showAllianceBoxLogSD(layerNum,parent,logData)
    require "luascript/script/game/scene/gamedialog/spy/spyAllianceBoxLogSD"
    local td = spyAllianceBoxLogSD:new()
    local titleStr = getlocal("spy_allianceBox")
    local params = {layerNum = layerNum, parent=parent, titleStr = titleStr, width = 530, height = 590, jpgBg=true, noTouch=true, logData=logData, needRefresh=true}
    td:init(params)
end

-- 情报点 联盟宝箱掉落概率展示
function spyVoApi:showAllianceBoxDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/spy/spyAllianceBoxDisplaySD"
    local td = spyAllianceBoxDisplaySD:new()
    local titleStr = getlocal("spy_allianceBoxDisplay")
    local params = {layerNum = layerNum, parent=parent, titleStr = titleStr, width = 530, height = 590, jpgBg=true, noTouch=true}
    td:init(params)
end
----------------------- 接口 -----------------------
-- 初始化
function spyVoApi:initData(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
	end
	socketHelper:spy_init(reqCallBack)
end

-- 开始抓捕间谍
function spyVoApi:requestArrestStart(callback,spyIdx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_arrestStart(reqCallBack,spyIdx)
end

-- 抓捕间谍
function spyVoApi:requestArrestOk(callback,spyIdx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_arrestOk(reqCallBack,spyIdx)
end

-- 审问间谍
function spyVoApi:trialSpy(spyIdx, callback)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_trial(spyIdx, reqCallBack)
end

-- 间谍答题
function spyVoApi:trialAnswer(callback, spyIdx, qid, chid)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            if sData.data.reward then
                FormatItem2(sData.data.reward,nil,true)
            end
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_answer(reqCallBack, spyIdx, qid, chid)
end

-- 收编间谍
function spyVoApi:trialCollec(callback, spyIdx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_collec(reqCallBack, spyIdx)
end

-- 间谍升级，突破
function spyVoApi:upLvSpy(spyIdx, callback)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_upLv(spyIdx, reqCallBack)
end

-- 间谍洗练
function spyVoApi:spyRefine(callback, spyIdx, washType)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_refine(spyIdx, washType, reqCallBack)
end

-- 保存洗练
function spyVoApi:spyRefineSave(callback, spyIdx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            G_showTipsDialog(getlocal("save_success"))
			if callback then
                callback(true)
            end
        end
    end
    socketHelper:spy_refineSave(spyIdx, reqCallBack)
end

-- 自动洗练
function spyVoApi:spyRefineAuto(callback, spyIdx, washType)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_refineAuto(spyIdx, washType, reqCallBack)
end

-- 派遣间谍做任务
function spyVoApi:spySendSpy(callback, idx, spys)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_sendSpy(reqCallBack, idx, spys)
end

-- 领取任务奖励
function spyVoApi:spyReceive(callback, idx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            if sData.data.reward then
                FormatItem2(sData.data.reward,nil,true)
            end
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_receive(reqCallBack, idx)
end

-- 分享联盟宝箱
function spyVoApi:spyShare(callback, idx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_share(reqCallBack, idx)
end

-- 获取军团分享的联盟宝箱列表
function spyVoApi:getUnionBox(callback)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_getUnionBox(reqCallBack)
end

-- 领取联盟宝箱
function spyVoApi:receiveBox(callback, ruid, et, idx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            if sData.data.reward then
                FormatItem2(sData.data.reward,true,true)
            end
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_receiveBox(reqCallBack, ruid, et, idx)
end

-- 联盟宝箱领取日志
function spyVoApi:getUnionBoxLog(callback, ruid, et, idx)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
                callback(sData.data.spyInquiry)
            end
        end
    end
    socketHelper:spy_receiveLog(reqCallBack, ruid, et, playerVoApi:getPlayerAid(), idx)
end

function spyVoApi:useSkill(callback, sid)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            if sid == "s2" then
                local c, s = self:getSkillInfo(sid)
                local sCfg = c[2][s[1]]
                FormatItem2(sCfg.reward,nil,true)
            end
			if callback then
                callback()
            end
        end
    end
    socketHelper:spy_useSkill(reqCallBack, sid)
end

-- 获取道具数量
function spyVoApi:getPropNum(propKey)
    local pNum = 0
    if self.props and self.props[propKey] then
        pNum = self.props[propKey]
    end
    return pNum
end

-- 更新道具数量
function spyVoApi:setPropNum(propKey, addNum)
    local oldNum = self:getPropNum(propKey)
    if self.props and self.props[propKey] then
        self.props[propKey] = self.props[propKey] + addNum
    end
end

-- 间谍信息配置
function spyVoApi:getSpyCfg(spyIdx, sortFlag)
    local ret
    if spyIdx then
        ret = self:getCfg("spyget")[spyIdx]
    else
        local temp = G_clone(self:getCfg("spyget"))

        if sortFlag == true or sortFlag == nil then
            local tb = {}
            for k, v in pairs(temp) do
                v.sortIndex = v.index
                v.sIndex = k
    
                table.insert(tb, v)
            end
            local function sortFunc(a,b)
                if a and b and a.sortIndex and b.sortIndex then
                    return tonumber(a.sortIndex)<tonumber(b.sortIndex)
                end
            end
            table.sort(tb, sortFunc)
            ret = tb
        else
            ret = temp
        end
    end
    return ret
end

-- 间谍后端数据
function spyVoApi:getSpyInfo(spyIdx)
    if spyIdx then
        local key = "spy"..spyIdx
        if self.info and self.info[key] then -- sc 分数, c 当日已经审讯的次数
            -- 重新判断下剩余审讯次数
            local temp = self.info[key]
            if temp.t and temp.t > 0 and G_isToday(temp.t) == false then
                self:resetTrialTime(spyIdx)
            end
            return self.info[key]
        end
    else
        return self.info
    end
end

function spyVoApi:getSpyLv(spyIdx)
    local bRet = 0
    local spyInfo = self:getSpyInfo(spyIdx)
    if spyInfo and spyInfo.lv and spyInfo.lv[1] then
        bRet = spyInfo.lv[1]
    end
    return bRet
end

-- 间谍属性信息（升级+突破） withRefine -- 是否包含洗练属性（默认不包含）
function spyVoApi:getSpyAttInfo(spyIdx, level, needBreakFlag, withRefine)
    local attInfo = {}
    local spyInfo = self:getSpyInfo(spyIdx)
    if spyInfo == nil or next(spyInfo) == nil then
        do return attInfo end
    end
    local lvInfo = spyInfo.lv
    local status = self:getTrialStatus(spyIdx)
    local lv = lvInfo[1]
    local breakLV = lvInfo[2] or 0 -- 突破等级
    local breakTimes = lvInfo[3] or 0 -- 突破次数
    if level then
        lv = level
    end

    local lvAllCfg = self:getSpyLvCfg(spyIdx)

    if lv > 0 then
        local bn = 0
        for i = 1, lv, 1 do
            if lvAllCfg[i] then
                -- 升级属性
                for k, v in pairs(lvAllCfg[i].lvattribute) do
                    if attInfo[k] then
                        attInfo[k] = attInfo[k] + v
                    else
                        attInfo[k] = v
                    end
                end
                -- 突破属性
                if lvAllCfg[i].surpassneed and lvAllCfg[i].brattribute then
                    bn = bn + 1
                    if breakTimes >= bn or (breakTimes < bn and needBreakFlag == true) then
                        for k, v in pairs(lvAllCfg[i].brattribute) do
                            if attInfo[k] then
                                attInfo[k] = attInfo[k] + v
                            else
                                attInfo[k] = v
                            end
                        end
                    end
                end
            end
        end
    end
    if withRefine == true and status == 4 then
        local refineAtt = self:getSpyRefineAtt(spyIdx)
        for k, v in pairs(refineAtt) do
            if attInfo[k] then
                attInfo[k] = attInfo[k] + v
            else
                attInfo[k] = v
            end
        end
    end
    return attInfo
end

-- 跨天重置审讯进度没满的情报元的审讯次数
function spyVoApi:resetTrialTime(spyIdx)
    local maxNeedScore = self:getCfg("scoremax")
    local key = "spy"..spyIdx
    if self.info[key] and self.info[key].sc < maxNeedScore then
        self.info[key].t = base.serverTime
        self.info[key].c = 0
    end
end

-- 间谍名字、图片
function spyVoApi:getSpyNameStr(spyIdx)
    return getlocal("spy_name_"..spyIdx)
end

-- 技能配置
function spyVoApi:getSkillCfg(sId)
    if sId then
        return self:getCfg("skill")[sId]
    else
        return self:getCfg("skill")
    end
end

-- 技能信息
function spyVoApi:getSkillInfo(sId)
    local cData = {"spy_skillIcon_"..sId..".png", self:getSkillCfg(sId)}
    local sData
    if self.skill and self.skill[sId] then
        sData = self.skill[sId]
    else
        sData = {0, 0, 0} -- {等级、生效时间、cd}
    end
    return cData, sData
end

-- 技能名字、描述
function spyVoApi:getSkillNameAndDesc(sId,lv)
    local c, s = self:getSkillInfo(sId)
    local sCfg = c[2]
    local sLv = lv or s[1]
    local paramTb = {0, 0}
    if sLv == 0 then
        sLv = 1 
    end
    if sLv > 0 then
        local single = sCfg[sLv]
        if sId == "s1" then
            paramTb = {single.para1}
        elseif sId == "s2" then
            local rd = FormatItem(single.reward, nil, true)
            local rStr = ""
            for k, v in pairs(rd) do
                rStr = rStr..(v.name.."*"..v.num)
                if k < #rd then
                    rStr = rStr..","
                end
            end
            paramTb = {rStr}
        elseif sId == "s3" then
            paramTb = {single.para2/60, single.para3*100}
        elseif sId == "s4" or sId == "s5" then
            paramTb = {single.para2/3600, single.para4*100}
        elseif sId == "s6" then
            paramTb = {single.para1}
        end
    end

    local nameStr = getlocal("spy_skill_name_"..sId)
    local descStr = getlocal("spy_skill_desc_"..sId, paramTb)
    local unlockDescStr = getlocal("spy_skill_unlockDesc", {sCfg[sLv].spylv})
    
    return nameStr, descStr, unlockDescStr
end

-- 当前可抓捕的间谍（卫星情报战界面显示）
function spyVoApi:getCanArrestSpyList()
    local bRet = {}
    local cfg = self:getCfg("spyget")
    for k, v in pairs(cfg) do -- 免费间谍，上一个抓完了，直接显示下一个
        if v.needprop == nil then -- 只处理免费间谍
            if self:getSpyInfo(k) == nil then
                table.insert(bRet, k)
                do break end
            end
        end
    end
    if self.spyidx and self.spyidx > 0 then
        if self:getCurSpyArrestStatus(self.spyidx) ~= 3 then
            table.insert(bRet, self.spyidx)
        end
    end
    return bRet
end

-- 获取当前抓捕间谍的结束时间
function spyVoApi:getArrestSpyEndTime(spyIdx)
    if self.spystats and self.spystats["spy"..spyIdx] then
        return self.spystats[tostring("spy"..spyIdx)]
    end
    return 0
end

-- 当前抓捕间谍的剩余时间
function spyVoApi:getArrestSpyLeftTime(spyIdx)
    local bRet = nil
    local t = self:getArrestSpyEndTime(spyIdx)
    if t > 0 then
        bRet = t - base.serverTime
    end
    return bRet
end

-- 获取当前抓捕间谍的状态 0=未开始 1=进行中 2=待领取 3=没有可抓捕的间谍
function spyVoApi:getCurSpyArrestStatus(spyIdx)
    local status, leftTime = 3, nil
    local cfg = self:getSpyCfg(spyIdx)
    if cfg then
        leftTime = self:getArrestSpyLeftTime(spyIdx)
        if leftTime then
            if leftTime > 0 then
                status = 1
            else
                status = 2 
            end
        else
            status = 0
        end
    end
    return status, leftTime
end

-- 获取间谍的状态  -1=没抓着 0=没审讯 1=正在审讯中 2=当日审讯结束 3=审讯进度满了 4=已收编
function spyVoApi:getTrialStatus(spyIdx)
    local status = -1
    local spyInfo = self:getSpyInfo(spyIdx)
    if spyInfo == nil then
        return status
    end
    local maxSc = self:getCfg("scoremax")
    local spyCfg = spyVoApi:getSpyCfg(spyIdx)
    local maxTimes = spyCfg.times -- 当日审讯次数上限
    local leftTime = maxTimes -- 剩余审讯次数

    if spyInfo and next(spyInfo) ~= nil then
        if spyInfo.co == 1 then -- 已经收编
            status = 4
        elseif spyInfo.sc and spyInfo.sc >= maxSc then -- 进度满了
            status = 3
        else
            local leftTrialNum = math.max(0, maxTimes - (spyInfo.c or 0))
            leftTime = leftTrialNum

            local questionData = spyInfo.q
            if questionData == nil or next(questionData) == nil then -- 没开始审讯的
                status = 0
            elseif questionData[#questionData][2] > 0 then -- 上一次审讯结束
                status = leftTrialNum <= 0 and 2 or 0
            else
                status = 1 
            end
        end
    end
    return status, leftTime, maxTimes
end

-- 采集速度提升buff
function spyVoApi:getGatherSpeedAdd()
    local buffNum = 0

    return buffNum
end

-- 一个间谍身上的所有洗练属性加成
function spyVoApi:getSpyRefineAtt(spyIdx)
    local attTb = {}
    local unSaveAtt
    local spyInfo = self:getSpyInfo(spyIdx)
    if spyInfo and spyInfo.att then
        if spyInfo.att[1] then
            attTb = spyInfo.att[1]
        end
        unSaveAtt = spyInfo.att[2] or {}
    end
    return attTb, unSaveAtt
end

-- 情报员强度
-- showUnSave: 使用未保存的值计算强度
function spyVoApi:getSpyStrength(spyIdx,showUnSave)
    local strength = 0
    local spyInfo = self:getSpyInfo(spyIdx)
    if spyInfo and spyInfo.lv and spyInfo.lv[1] and spyInfo.lv[1] > 0 then
        local spyLv = spyInfo.lv[1]
        local breakLv = spyInfo.lv[2]
        -- 等级、突破（技能）
        local lvCfg = self:getSpyLvCfg(spyIdx, spyLv)
        if lvCfg.passpower and spyLv == breakLv then -- 到达突破等级，并且已经突破
            strength = strength + lvCfg.passpower
        else
            strength = strength + lvCfg.lvpower
        end
    end
    -- 洗练
    local refinAtt, unSaveAtt = self:getSpyRefineAtt(spyIdx)
    local attTb = showUnSave == true and unSaveAtt or refinAtt
    -- 洗练前端战力系数：向下取整【sum（accuracy，evade，crit，anticrit）/21+sum（arp，armor）/1750】*85400）
    if attTb and next(attTb) then
        local t1 = 0
        local t2 = 0
        for k, v in pairs(attTb) do
            if k == "accuracy" or k == "evade" or k == "crit" or k == "anticrit" then
                t1 = t1 + v
            elseif k == "arp" or k == "armor" then
                t2 = t2 + v
            end
        end
        strength = strength + (t1/21 + t2/1750)
    end
    if strength > 0 then
        strength = math.floor(strength*85400)
    end
    return strength
end

-- 系统总强度
function spyVoApi:getTotalStrength()
    local total = 0
    local spyNum = #self:getSpyCfg()
    for i = 1, spyNum, 1 do
        local each = self:getSpyStrength(i)
        total = total + each
    end
    return total
end

-- 系统属性汇总
function spyVoApi:getSysAtt()
    local totalAtt = {}
    local spyNum = #self:getSpyCfg()
    for i = 1, spyNum, 1 do
        local each = self:getSpyAttInfo(i, nil, nil, true)
        for k, v in pairs(each) do
            if totalAtt[k] then
                totalAtt[k] = totalAtt[k] + v
            else
                totalAtt[k] = v
            end
        end
    end
    return totalAtt
end

-- 情报员等级配置
function spyVoApi:getSpyLvCfg(spyIdx, lv)
    local spyCfg = self:getSpyCfg(spyIdx)
    local lvAllCfg = self:getCfg("lvup")[spyCfg.lvGroup]
    if lv then
        return lvAllCfg[lv], spyCfg.maxlv
    end
    return lvAllCfg, spyCfg.maxlv
end

-- 情报员突破到breakTime次时获得的技能等级和等级上限
function spyVoApi:getSpyBreakInfo(spyIdx, breakTime)
    local initSkillLv = 0 -- 初始技能0级
    local initLv = 10 -- 初始等级上限
    local perAddLv = 1 -- 每次突破提升的技能等级
    local perAddSpyLV = 10 -- 每次突破提升的情报员等级上限
    local lvAllCfg, maxSpyLv = self:getSpyLvCfg(spyIdx)
    return initSkillLv + breakTime*perAddLv, math.min(initLv + breakTime*perAddSpyLV, maxSpyLv) 
end

-- 获取可以攻击的情报点列表
function spyVoApi:getInformationList()
    local bRet = {}
    if self.boxinfo then
        for k, v in pairs(self.boxinfo) do
            local status = self:getInformationStatus(v)
            if status < 3 then
                v[7] = k -- 序号，用于找数据
                if v[8] == nil then
                    v[8] = 0
                end
                table.insert(bRet,v)
            end
        end
    end
    local function sortHandler(a,b)
        if a and b and a[8] and b[8] then
            return a[8] < b[8]
        end
        return false
    end
    table.sort(bRet, sortHandler)
    return bRet
end

function spyVoApi:getBoxInfoData(idx)
    if self.boxinfo and self.boxinfo[idx] then
        return self.boxinfo[idx]
    end
end

-- 获取情报点的状态 0=未开始 1=进行中 2=待领取 3=待分享 4=分享倒计时 5=废弃
function spyVoApi:getInformationStatus(data)

    local status, leftTime = 0, nil
    local cfg = self:getCfg("box")[data[1]]
    if data[4] ~= 1 then -- 未领奖
        if data[3] > 0 then -- 开始了
            if base.serverTime < data[3] then -- 进行中
                status = 1
                leftTime = data[3] - base.serverTime
            else -- 待领奖
                status = 2
            end
        end
    else
        -- 领奖了
        if data[5] and data[5] > 2 then -- 有联盟宝箱
            if data[6] == 0 then -- 未分享,显示存在倒计时
                status = 3
                leftTime = data[5] - base.serverTime
                if leftTime <= 0 then
                    status = 5
                    leftTime = nil
                end
            else
                status = 4 -- 分享了，显示分享倒计时
                leftTime = data[6] - base.serverTime
                if leftTime <= 0 then
                    status = 5
                    leftTime = nil
                end
            end
        else
            status = 5
        end
    end
    return status, leftTime
end

-- 剩余的寻宝次数
function spyVoApi:getSearchLeftNum()
    local maxNum = self:getCfg("searchtime")
    return maxNum - (self.searchnum or 0)
end

-- 获取某间谍当前审讯的问题id
function spyVoApi:getSpyCurQuestionId(spyIdx)
    local spyInfo = self:getSpyInfo(spyIdx)
    if spyInfo and spyInfo.q then
        for k, v in pairs(spyInfo.q) do
            if v[2] and v[2] == 0 then
                return v[1],k
            end
        end
    end
end

-- 获取某间谍对某题目的正确选项idx
function spyVoApi:getQuestionRightAnswerIdx(spyIdx, qid)
    local cfg = self:getCfg("question")[qid]
    for i = 1, 4, 1 do
        if cfg["choice"..i] then
            for k, v in pairs(cfg["choice"..i]) do
                if G_checkIsSameNumber(spyIdx, v) == true then
                    return i
                end
            end
        end
    end
    return 0
end

-- 获取已经收编的间谍（可训练可派遣）
function spyVoApi:getCanTrainSpyList()
    local bRet = {}
    local allSpy = self:getSpyCfg()
    for k, v in pairs(allSpy) do
        if self:getTrialStatus(k) == 4 then
            table.insert(bRet, k)
        end
    end
    return bRet
end

-- 获取洗练状态 有未保存的返回1 
function spyVoApi:getRefineStatus(spyIdx)
    local realAttData, unSaveAttData = self:getSpyRefineAtt(spyIdx)
    if unSaveAttData and next(unSaveAttData) ~= nil then
        return 1
    end
    return 0
end

function spyVoApi:getWashCfg(spyIdx)
    if spyIdx then
        local spyCfg = self:getSpyCfg(spyIdx)
        return self:getCfg("washlimit")[spyCfg.lvGroup]
    else
        return self:getCfg("washlimit")
    end
end

-- 获取当前洗练的属性加成信息
function spyVoApi:getRefineAttInfo(spyIdx)
    local realAttData, unSaveAttData = self:getSpyRefineAtt(spyIdx)
    local bRet = {cur={},diff={},max={}}
    local attListCfg = self:getWashCfg(spyIdx)
    bRet.max = G_clone(attListCfg.quality[1])
    for k, v in pairs(bRet.max) do
        bRet.cur[k] = 0
        if realAttData and realAttData[k] then
            bRet.cur[k] = G_clone(realAttData[k])
        end
    end
    for k, v in pairs(bRet.cur) do
        local colorQ, attQ = self:getRefineAttQuality(spyIdx,k)
        if attQ > 0 then
            local cfg = attListCfg.quality[attQ] or attListCfg.quality[#attListCfg.quality]
            bRet.max[k] = G_clone(cfg[k])
        end
    end
    if unSaveAttData and next(unSaveAttData) ~= nil then
        for k, v in pairs(unSaveAttData) do
            bRet.diff[k] = v - (bRet.cur[k] or 0)
            bRet.diff[k] = tonumber(string.format("%.4f",bRet.diff[k]))
        end
    end
    return bRet
end

-- 获取间谍洗练某个属性的品质 0=无 1=绿 2=蓝 3=紫 4=橙
function spyVoApi:getRefineAttQuality(spyIdx,attKey)
    local colorQ, attQ = 0, 0
    local realAttData = self:getSpyRefineAtt(spyIdx)
    if realAttData[attKey] then
        local attListCfg = self:getWashCfg(spyIdx)
        local spyLv = self:getSpyLv(spyIdx)
        for quality, list in pairs(attListCfg.quality) do
            if realAttData[attKey] and realAttData[attKey] >= list[attKey] and spyLv >= attListCfg.lvneed[quality] then
                colorQ = quality
                attQ = quality
                local lvLimit2 = attListCfg.lvneed[quality+1] or attListCfg.lvneed[#attListCfg.lvneed]
                if spyLv >= lvLimit2 then
                    attQ = attQ + 1
                else
                    colorQ = colorQ - 1
                    do break end
                end
            end
        end
    end
    if colorQ > 4 then -- 目前最大是橙色
        colorQ = 4
    end
    return colorQ, attQ
end

-- 获取联盟宝箱列表
function spyVoApi:getAllianceBoxList()
    local bRet = {}
    if self.boxinfo then
        for k, v in pairs(self.boxinfo) do
            local status = self:getInformationStatus(v)
            if status == 3 then
                v[7] = k
                table.insert(bRet,v)
            end
        end
    end
    return bRet
end

-- 联盟宝箱剩余领取次数
function spyVoApi:getRewardBoxLeftNum()
    local num = self.rboxnum or 0
    local maxNum = self:getCfg("unionget")
    return maxNum - num
end

function spyVoApi:getShareBoxData(idx)
    if idx and self.unionBox[idx] then
        return self.unionBox[idx]
    end
end

-- 军团分享的宝箱列表
function spyVoApi:getCanShowShareBoxList()
    local bRet = {}
    if self.unionBox then
        for k, v in pairs(self.unionBox) do
            if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
                if v[5] and v[5] > base.serverTime then
                    v[7] = k
                    table.insert(bRet,v)
                end
            end
        end
        for k, v in pairs(self.unionBox) do
            if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == false then
                if v[5] and v[5] > base.serverTime then
                    v[7] = k
                    table.insert(bRet,v)
                end
            end
        end
    end
    return bRet
end

-- 获取分享的联盟宝箱领取状态 0=不可领取 1=可领取 2=已领取
function spyVoApi:getShareBoxStatus(boxData)
   local bRet = 1 
   if boxData then
        if boxData[4] and boxData[4] >= self:getCfg("unionnum") then
            bRet = 0
        end
        if boxData[5] and boxData[5] <= base.serverTime then
            bRet = 0
        end
        if self.rbox and boxData[2] and boxData[5] then
            for k, v in pairs(self.rbox) do
                if G_checkIsSameString(v, boxData[2] .. "-" .. boxData[5] .. "-" .. boxData[6]) == true then
                    bRet = 2
                    do break end
                end
            end
        end
   end
   return bRet
end

function spyVoApi:getPowerClassPercent(idx)
    local percent, num = 0, 0
    local spyList = self:getCfg("spyget")
    if idx == 1 then -- 升级
        local score, total = 0, 0
        for k, v in pairs(spyList) do
            local lv = self:getSpyLv(k)
            score = score + lv
            total = total + v.maxlv
            if lv < v.maxlv then
                num = num + 1
            end
        end
        if total > 0 then
            percent = score / total
        end
    elseif idx == 2 then -- 洗练
        local score, total = 0, 0
        for k, v in pairs(spyList) do
            local curAtt = spyVoApi:getSpyRefineAtt(k)
            local washCfg = spyVoApi:getWashCfg(k)
            local cfg = washCfg.quality[#washCfg.quality]
            local allIsFull = true
            for k, v in pairs(cfg) do
                total = total + 1
                if curAtt and curAtt[k] and curAtt[k] >= v then
                    score = score + 1
                else
                    allIsFull = false
                end
            end
            if allIsFull == false then
                num = num + 1
            end
        end
        if total > 0 then
            percent = score / total
        end
    end
    return percent, num
end

-- 检查洗练道具还够洗练一次不
function spyVoApi:checkSpyWashPropNumOk(washType)
    local cfg = self:getCfg("propwash")[washType]
    local item = FormatItem(cfg.needprop, nil, true)[1]
    if self:getPropNum(item.key) >= item.num then
        return true
    end
    return false
end

function spyVoApi:getSkillType(key)
    local cfg = self:getCfg("spyget")
    for k, v in pairs(cfg) do
        if G_checkIsSameString(v.skill, key) == true then
            return v.skillType
        end
    end
    return 1
end

function spyVoApi:getSpyIdxBySkillKey(key)
    local cfg = self:getCfg("spyget")
    for k, v in pairs(cfg) do
        if G_checkIsSameString(v.skill, key) == true then
            return v.index
        end
    end
end

-- 间谍是否已派出
function spyVoApi:checkSpyIsDispatched(spyIdx)
    if self.boxinfo then
        for k, v in pairs(self.boxinfo) do
            local status = self:getInformationStatus(v)
            if (status == 1 or status == 2) and v[2] and G_checkIsSameNumber(v[2][1],spyIdx) == true then -- 进行中或未领取时，间谍占用
                return true
            end
        end
    end
    return false
end

-- 是否没有收编的间谍
function spyVoApi:checkNoSpy()
    local allSpy = self:getSpyCfg(nil,false)
    for k, v in pairs(allSpy) do
        if self:getTrialStatus(k) == 4 then
            return false
        end
    end
    return true
end

-- 获取1234的随机顺序
function spyVoApi:getRandNumTb()
    local bRet = {}
    local tmp = {1,2,3,4}
    for i = 1, 4, 1 do
        local k = math.random(1,#tmp)
        table.insert(bRet, tmp[k])
        table.remove(tmp,k)
    end
    return bRet
end

function spyVoApi:getSpyUnlockStr(spyIdx)
    local spyCfg = self:getSpyCfg(spyIdx)
    if spyCfg.needprop then
        local item = FormatItem(spyCfg.needprop, nil, true)[1]
        return getlocal("spy_unlock_2",{item.name})
    elseif spyCfg.needspy and spyCfg.needlv then
        if spyVoApi:getSpyLv(spyCfg.needspy) >= spyCfg.needlv then
            return getlocal("spy_unlock_3")
        else
            return getlocal("spy_unlock_1",{self:getSpyNameStr(spyCfg.needspy),spyCfg.needlv})
        end
    end
    return getlocal("spy_unlock_3")
end

function spyVoApi:checkWashIsFull(spyIdx)
    local data = self:getRefineAttInfo(spyIdx)
    if data and data.cur then
        for k, v in pairs(data.cur) do
            if data.max and data.max[k] and v < data.max[k] then
                return false
            end
        end
    end
    return true
end

function spyVoApi:checkSpyLvIsMax(spyIdx)
    local lv = self:getSpyLv(spyIdx)
    local cfg, maxLv = self:getSpyLvCfg(spyIdx)
    return lv >= maxLv
end

function spyVoApi:getWashLimitNeedLv(spyIdx)
    local cfg = self:getWashCfg(spyIdx)
    local lv = self:getSpyLv(spyIdx)
    if cfg and cfg.lvneed then
        for k, v in pairs(cfg.lvneed) do
            if lv < v then
                return v
            end
        end
    end
end

function spyVoApi:getPropIconBgPic(key)
    local qulity = self:getCfg("propquality")[key]
    local tb = {"iconBg_gray.png","iconBg_green.png","iconBg_blue.png","iconBg_purple.png","iconBg_orange.png","iconBg_red.png"}
    return tb[qulity]
end

function spyVoApi:getSkillMaxLv(sId)
    local bRet = 0
    local cfg = self:getSkillCfg(sId)
    if cfg then
        bRet = cfg[#cfg].lv
    end
    return bRet
end

-- 获取技能生效持续的剩余时间 没有持续时间的技能没有
function spyVoApi:getSkillActiveLeftTime(sId, skillData)
    local bRet = nil
    if skillData and skillData[2] > 0 then -- 效果持续的结束时间
        if sId == "s3" or sId == "s4"  then
            bRet = skillData[2] - base.serverTime
        end
    end
    return bRet
end

-- 是否有待分享的宝箱
function spyVoApi:checkHasWaitShareBox()
    local tb = self:getAllianceBoxList()
    if tb and #tb > 0 then
        return true
    end
    return false
end

-- 是否有待领取的宝箱
function spyVoApi:checkHasCanGetBox()
    local tb = self:getCanShowShareBoxList()
    if tb then
        for k, v in pairs(tb) do
            if self:getShareBoxStatus(v) == 1 and spyVoApi:getRewardBoxLeftNum() > 0 then
                return true
            end
        end
    end
    return false
end

function spyVoApi:checkBoxShowRedPoint()
    return self:checkHasWaitShareBox() or self:checkHasCanGetBox()
end