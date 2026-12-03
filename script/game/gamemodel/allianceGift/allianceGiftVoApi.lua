require "luascript/script/config/gameconfig/allianceGiftCfg"
allianceGiftVoApi={

    totalExp=0, -- 等级宝箱经验值（每升一级都清零）
    boxLv=0, -- 宝箱等级
    maxGotBoxLv=0, -- 已经领取奖励的最大宝箱等级
    giftList={},-- 礼物列表
    hideSelfInfo=0, -- 隐藏个人购买信息 1 隐藏
    onePageCount=20, -- 每页的礼物数量
    rewardsNum=0, -- 总礼物数量
    curPage=0, -- 当前是哪一页
    initFlag=false,
    lastInitTs = 0, -- 上次初始化的时间
    rewardFlag = 0, -- 是否有军团奖励
}

function allianceGiftVoApi:clear()
    self.totalExp = 0
    self.boxLv = 0
    self.maxGotBoxLv = 0
    self.giftList = {}
    self.hideSelfInfo = 0
    self.curPage = 0
    self.initFlag = false
    self.lastInitTs = 0
    self.rewardFlag = 0
end

function allianceGiftVoApi:initWithData(data)
    if data then
        if data.rewards then
            -- {{
            --     "index":"261031837_1_1625075009", -- 唯一id
            --     "nickname": "pl0003356323", -- 购买者昵称
            --     "boxLv": 1,
            --     "gid": 1, -- 礼包id （和配置的gid对应）
            --     "buyerUid": 3000335, -- 购买者uid
            --     "isHide": 1, -- 隐藏信息
            --     "deadline": 1624825676, -- 过期时间
            --     "s": 0, -- 领取状态
            --     "reward":{"p": {"p19": 1}} -- 领取到的奖励
            -- }}
            -- if data.rewards.rewards then

            -- end
            if data.rewards.rewardsFlag then
                self:setRewardFlag(data.rewards.rewardsFlag)
            end

            if data.rewards.boxRewardLv then
                self.maxGotBoxLv = data.rewards.boxRewardLv
            end
        end

        if data.boxRewardLv then
            self.maxGotBoxLv = data.boxRewardLv
        end

        if data.rewardsNum then
            self.rewardsNum = data.rewardsNum
        end

        if data.allianceBoxExp then
            self.totalExp = data.allianceBoxExp
        end

        if data.allianceBoxLv then
            self.boxLv = data.allianceBoxLv
        end

        if data.isHide then
            self.hideSelfInfo = data.isHide
        end

        if self.initFlag == false then
            self.initFlag = true
        end

    end
end

-- 是否有军团礼物（军团建筑气泡用）
function allianceGiftVoApi:getRewardFlag()
    return self.rewardFlag
end

function allianceGiftVoApi:setRewardFlag(flag)
    self.rewardFlag = flag
end

-- 每页军团礼物的数量
function allianceGiftVoApi:getOnePageNum()
	return self.onePageCount
end

-- 总页数
function allianceGiftVoApi:getAllPageNum()
    local totalNum = self:getTotalGiftNum()
    local onePageCount = self:getOnePageNum()
    return math.ceil(totalNum/onePageCount)
end

-- 当前是第几页
function allianceGiftVoApi:getCurPageNum()
    return self.curPage
end

-- 重置页码
function allianceGiftVoApi:setCurPageNum(page)
    self.curPage = page
end

-- 礼物总数量
function allianceGiftVoApi:getTotalGiftNum()
    return self.rewardsNum
end

-- 还有没有更多的礼物
function allianceGiftVoApi:hasMoreGift()
    local hasMore = false
    local totalNum = self:getTotalGiftNum()
    local num = SizeOfTable(self.giftList)
	if num < totalNum then
		hasMore = true
	end
    return hasMore
end

-- 添加新的联盟礼物
function allianceGiftVoApi:addGifts(rewards)
    if rewards and rewards.rewards then
        local data = rewards.rewards
        for i = 1, #data do
            local exist = false
            for i1 = 1, #self.giftList do
                if self.giftList[i1].index == data[i].index then
                    exist = true
                    do break end
                end
            end
            if exist == false then
                table.insert(self.giftList, data[i])
            end
        end
        
    end

end

-- 原始礼物列表
function allianceGiftVoApi:getOriginGiftList()
    return self.giftList
end

-- 重置礼物列表（用于删除之后礼物列表的刷新）
function allianceGiftVoApi:resetGiftList(list)
    self.giftList = list
end

-- 配置
function allianceGiftVoApi:getConfig(key)
    local cfg
    if key and allianceGiftCfg[key] then
        cfg = allianceGiftCfg[key]
    else
        cfg = allianceGiftCfg
    end
    return cfg
end

-- 等级宝箱配置
function allianceGiftVoApi:getLvRewardCfg()
    return self:getConfig("lvRewardList")
end

-- 当前经验值
function allianceGiftVoApi:getTotalExp()
    return self.totalExp
end

-- 军团宝箱等级
function allianceGiftVoApi:getGiftLv()
    return self.boxLv
end

-- 某个等级对应的宝箱配置
function allianceGiftVoApi:getCurBoxCfg(boxLv)
    local allLvCfg = self:getLvRewardCfg()
    local lvRewardCfg = allLvCfg[1] -- 默认显示1级的宝箱
    if boxLv and boxLv > 0 then
        lvRewardCfg = allLvCfg[boxLv]
    end
    return lvRewardCfg
end

-- 礼包配置
function allianceGiftVoApi:getGiftCfg(gid)
    local allCfg = self:getConfig("giftList")
    if gid and allCfg[gid] then
        return allCfg[gid]
    end
    return allCfg
end

-- 根据gid获取礼包的图片
function allianceGiftVoApi:getGiftBoxIcon(gid)
    local boxSpStr
    if gid then
        local giftCfg = self:getGiftCfg(gid)
        if giftCfg then
            if giftCfg.activeType=="hylb" then
                boxSpStr =  "allianceGift_infoStation"..giftCfg.quality..".png"
            else
                boxSpStr =  "allianceGift_smallBox"..giftCfg.quality..".png"
            end
        end
    end
    return boxSpStr
end

-- 是否勾选隐藏个人信息
function allianceGiftVoApi:getHideFlag()
    return self.hideSelfInfo
end

-- 已经领取奖励的最大宝箱等级
function allianceGiftVoApi:getHasGotBoxMaxLv()
    return self.maxGotBoxLv
end

-- 配置的最大宝箱等级
function allianceGiftVoApi:getBoxMaxLvCfg()
    return #allianceGiftVoApi:getLvRewardCfg()
end

-- 前端需要展示的宝箱
function allianceGiftVoApi:getShowBoxLv()
    -- 最大等级（配置）
    local maxBoxLv = self:getBoxMaxLvCfg()
    -- 已经领取奖励的最大宝箱等级 
    local hasGotBoxMaxLv = self:getHasGotBoxMaxLv()
    -- 展示第一个能领取的宝箱 || 下一级即将可领取的宝箱
    local showLv = hasGotBoxMaxLv + 1
    if hasGotBoxMaxLv >= maxBoxLv then -- 配置的所有等级宝箱都领过了
        showLv = maxBoxLv
    end

    return showLv
end

-- 联盟礼物列表
function allianceGiftVoApi:getGiftList()
    local tb = G_clone(self.giftList)
    local tempTb = {}
    for k, v in pairs(tb) do
        if base.serverTime < v.deadline then -- 只有没过期的那些
            local sortIdx = k
            if v.s == 1 then -- 领过的
                sortIdx = 0 * 10000000000 + v.deadline
            else -- 可领取的
                sortIdx = 2 * 10000000000 + v.deadline
            end

            v.sortIdx = sortIdx
            table.insert(tempTb, v)
        end
    end

    local function sortFun(a,b)
		return a.sortIdx > b.sortIdx
	end
	table.sort(tempTb, sortFun)

    return tempTb
end

-- 判断是否有可领取的联盟礼物（做红点提示）
function allianceGiftVoApi:getGiftRewardNum()
    local rewardNum = 0
    -- 礼物数量
    local tb = self:getOriginGiftList()
    for k, v in pairs(tb) do
        if v.s == 0 and base.serverTime < v.deadline then
            rewardNum = rewardNum + 1
        end
    end

    -- 等级宝箱可领取的数量
    local hasGotBoxMaxLv = self:getHasGotBoxMaxLv()
    local curBoxLv = self:getGiftLv()
    local boxCount = math.max(0, curBoxLv - hasGotBoxMaxLv)
    rewardNum = rewardNum + boxCount

    return rewardNum
end

-- 判断是否有可领取的联盟礼物
function allianceGiftVoApi:getGiftRewardNum2()
    local rewardNum = 0
    -- 礼物数量
    local tb = self:getOriginGiftList()
    for k, v in pairs(tb) do
        if v.s == 0 and base.serverTime < v.deadline and v.gid>=21 and v.gid<=25 then
            rewardNum = rewardNum + 1
        end
    end

    return rewardNum
end

-- 开关开了没
function allianceGiftVoApi:checkOpen()
    local flag = false
    if base.allianceGiftSwitch == 1 then
        flag = true
    end
    return flag
end

-- 获取礼包名字
function allianceGiftVoApi:getGiftName(activeType, version)
    -- local nameStr = getlocal("alliance_gift_name_"..giftCfg.quality)
    local nameStr = getlocal("activity_"..activeType.."_title")
    if activeType == "mrthlb" then

    elseif activeType == "zzjx" then
        if version > 1 then -- 军团礼物显示更改名称 [2021/06/17 by wangdongqi]
            nameStr = getlocal("activity_zzjx_title_v"..version)
        end
        
    elseif activeType == "zzjx2" then
        if version == 1 or version == 2 then
            nameStr = getlocal("activity_"..activeType.."_title")
        else
            nameStr = getlocal("activity_zzjx2_title_v"..version)
        end
    end

    return nameStr
end

-- 军团或个人是否满足条件
-- -1个人等级不足  -2没军团   -3军团等级不足  -4开关没开
function allianceGiftVoApi:checkCanGetData()
    local flag, code = true, 0

    -- 开关没开
    local openFlag = allianceGiftVoApi:checkOpen()
    if openFlag == false then
        flag = false
        code = -4
        do return flag, code end
    end

    -- 个人等级限制
    local playerLv = playerVoApi:getPlayerLevel()
    local needUserLevel = self:getConfig("openLv")
    if playerLv < needUserLevel then
        flag = false
        code = -1
        do return flag, code end
    end

    -- 军团等级限制
    local needAllianceLv = self:getConfig("allianceLvLimit")
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance == nil then -- 没军团
        flag = false
        code = -2
        do return flag, code end
    elseif selfAlliance and selfAlliance.level and selfAlliance.level < needAllianceLv then -- 军团等级不足
        flag = false
        code = -3
        do return flag, code end
	end

    return flag, code
end

function allianceGiftVoApi:tick()
    -- local flag = self:checkCanGetData()
    -- if flag == true and self.initFlag == false and base.serverTime > self.lastInitTs + 60 then
    --     self.lastInitTs = base.serverTime
    --     -- 初始化模块数据
    --     self:initData(0)
    -- end
end

------------------------ 接口 -----------------------
-- 数据初始化
function allianceGiftVoApi:initData(pageNum, callBack)
    local pageCount = self:getOnePageNum()
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            if sData.data and sData.data.allianceGiftInfo and sData.data.allianceGiftInfo.rewards then
                local rewards = sData.data.allianceGiftInfo.rewards
                self:addGifts(rewards)
            end

            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:allianceGiftInit(pageNum, pageCount, requestCallBack)
end


-- 领取宝箱奖励
function allianceGiftVoApi:getLvReward(lv, callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end

            -- 奖励提示
            if sData.data.allianceGiftInfo and sData.data.allianceGiftInfo.rewards then
                FormatItem2(sData.data.allianceGiftInfo.rewards,true,true)
            end
        end
    end
    socketHelper:allianceGiftGetLvReward(lv, requestCallBack)
end

-- 领取联盟礼物
function allianceGiftVoApi:getGiftReward(gIndex, callBack, ishylx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            -- 奖励提示
            if sData.data.allianceGiftInfo and sData.data.allianceGiftInfo.rewardItem then
                -- 刷新对应礼物状态
                for i = 1, #self.giftList do
                    if self.giftList[i].index == gIndex then
                        self.giftList[i].reward = sData.data.allianceGiftInfo.rewardItem
                        self.giftList[i].s = 1
                        do break end
                    end
                end
                if ishylx==true then
                    self.giftList = {}
                    self:addGifts(sData.data.allianceGiftInfo.rewards)
                end

                FormatItem2(sData.data.allianceGiftInfo.rewardItem,true,true)

                if callBack then
                    callBack()
                end
            end
        end
    end
    if ishylx==true then
        socketHelper:allianceGiftGetAllreward(requestCallBack)
    else
        socketHelper:allianceGiftGetGiftReward(gIndex, requestCallBack)
    end
end

-- 删除领取过的记录
function allianceGiftVoApi:deleteGetLog(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:allianceGiftLogDelete(requestCallBack)
end

-- 隐藏个人购买信息
function allianceGiftVoApi:setHideFlag(flag, callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:hideSelfInfo(flag, requestCallBack)
end

----------------
-- 军团礼包主界面
function allianceGiftVoApi:showMainDialog(layerNum)
    -- 开关没开
    local openFlag = allianceGiftVoApi:checkOpen()
    if openFlag == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
        do return end
    end

    -- 个人等级限制
    local playerLv = playerVoApi:getPlayerLevel()
    local needUserLevel = self:getConfig("openLv")
    if playerLv < needUserLevel then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv", {needUserLevel}),30)
        do return end
    end

    -- 军团等级限制
    local needAllianceLv = self:getConfig("allianceLvLimit")
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance == nil then -- 没军团
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
		do return end
    elseif selfAlliance and selfAlliance.level < needAllianceLv then -- 军团等级不足
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_acPrompt_1",{needAllianceLv}),30)
		do return end
	end

    require "luascript/script/game/scene/gamedialog/allianceDialog2021/allianceGiftDialog"
    tbArr = {}
    local td=allianceGiftDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_gift"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-----------------------------------
-- 展示宝箱对应的奖池 对应道具type “allianceGift”
function allianceGiftVoApi:showBoxRp(layerNum,boxLv,gid)
    if boxLv and boxLv > 0 then
        require "luascript/script/config/gameconfig/allianceGiftCfg"
        local btnTb={{name=getlocal("confirm"),callback=function()end}}
        local sbReward
        for k, v in pairs(allianceGiftCfg.giftRewardList[1]) do
            if v.lv == boxLv then
                sbReward = FormatItem(allianceGiftCfg[v.rPool],nil,true)
            end
        end
        local titleStr=getlocal("alliance_gift_name_"..allianceGiftCfg.giftList[tonumber(gid)].quality)
        local desStr=getlocal("ac_mrthlb_lb8",{titleStr})
        bagVoApi:showPropDisplaySmallDialog(layerNum+1,sbReward,titleStr,desStr,btnTb)
    else
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_mrthlb_lb7"),nil,200)
    end
    
end