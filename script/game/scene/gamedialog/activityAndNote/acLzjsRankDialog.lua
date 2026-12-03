-- 活动 2022年端午节活动 排行榜界面
acLzjsRankDialog=commonDialog:new()

function acLzjsRankDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    nc.selectedTabIndex = 0

    require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsRankTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsRankTab2"

    G_ap("public/acBbw/acBbwImages2021")

    return nc
end

function acLzjsRankDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)


    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-75)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acLzjsRankDialog:initTableView()
    self.selectStage = acLzjsVoApi:getCurStageNum()

    local function refreshFunc()
        self:initContent()
    end
    acLzjsVoApi:requestRankData(refreshFunc) -- 获取排行数据
end

function acLzjsRankDialog:initContent()
    self.totalStages = acLzjsVoApi:getAcCfg("stages")

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    self:initBannerAndBottom()

    self:tabClick(0)
end

-- banner
function acLzjsRankDialog:initBannerAndBottom()
    local fontSize = G_getLS(20, 18)
    local appearVersion = acLzjsVoApi:getAppear()
    -- banner
    local bkgStr = "public/acLzjs/ac_lzjs_bannerRank_v"..appearVersion..".jpg"
    if appearVersion == 3 then
        bkgStr = "public/acLzjs/ac_lzjs_bannerRank_v3.png"
    end
	local topbg = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_VisibleSizeWidth*0.5,G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=11})
    if appearVersion == 2 then
        topbg:setPositionY(G_SH-80)
    end

    -- 对应阶段的时间展示
    local lbY = G_getH(topbg) - 90
    if appearVersion == 2 then
        lbY = G_getH(topbg) - 80
    end
    local stageSt, stageEt = acLzjsVoApi:getTimeRangeByStage(self.selectStage)
    local timeStr = activityVoApi:getActivityTimeStr(stageSt, stageEt)
    self.timeLabel = G_addWrapLb(topbg, ccp(G_getW(topbg)/2, lbY), timeStr, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 1})
    -- i
    G_addInfoBtn(topbg, self.layerNum, ccp(G_getW(topbg) - 20, lbY), 4, "ac_lzjsv"..appearVersion.."_info", {childNum=1, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {acLzjsVoApi:getAcCfg("pRankScoreLimit"), acLzjsVoApi:getAcCfg("aRankDistanceLimit")}}})

    -- 排行奖励预览按钮
    local function showPreviewSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acLzjsVoApi:showRankRewardSD(self.selectStage, self.layerNum+1)
    end

    G_addBtn(topbg, self.layerNum, ccp(G_getW(topbg) - 25,G_getH(topbg)-315), " ", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showPreviewSD, {anchorCcp=ccp(1, 0.5)})

    local vo = acLzjsVoApi:getAcVo()
    if vo.acCfg.stages > 1 then
        -- 切换阶段的左右按钮
        local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "ac_lzjs_bottomBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0, 0), childNum=3})
        local function btnSwitchHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if tag == 1001 then -- 左切
                self.selectStage = self.selectStage - 1
            elseif tag == 1002 then -- 右切
                self.selectStage = self.selectStage + 1
            end
            self:updateUI()
        end
        local switchBtnY = 40
        self.btnLeft = G_addBtn(btnBg, self.layerNum, ccp(15, switchBtnY), "", "ac_lzjs_btnLeft.png", "ac_lzjs_btnLeft.png", btnSwitchHandler, {anchorCcp=ccp(0, 0.5), childNum=2, touchNum=4, tag=1001})
        self.btnRight = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)-15, switchBtnY), "", "ac_lzjs_btnRight.png", "ac_lzjs_btnRight.png", btnSwitchHandler, {anchorCcp=ccp(1, 0.5), childNum=2, touchNum=4, tag=1002})

        self.stageNumLb = G_addLb(btnBg, ccp(G_getW(btnBg)/2, switchBtnY), getlocal("ac_lzjs_lb_rewardTab"..self.selectStage), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
        self.btnBgH = G_getH(btnBg)
    end
    -- 自己的排行信息（个人或者军团的）
    self:refreshBotRankInfo()
end

function acLzjsRankDialog:refreshSwitchBtn()
    local vo = acLzjsVoApi:getAcVo()
    if vo.acCfg.stages <= 1 then
        return
    end
    self.btnLeft:setEnabled(self.selectStage > 1)
    self.btnRight:setEnabled(self.selectStage < self.totalStages)
    if self.stageNumLb and tolua.cast(self.stageNumLb, "CCLabelTTF") then
        self.stageNumLb:setString(getlocal("ac_lzjs_lb_rewardTab"..self.selectStage))
    end
end

function acLzjsRankDialog:refreshBotRankInfo()
    if self.rankInfoBg and tolua.cast(self.rankInfoBg, "LuaCCScale9Sprite") then
        self.rankInfoBg:removeFromParentAndCleanup(true)
        self.rankInfoBg = nil
    end
    local rH = self.btnBgH or 0
    local rankInfoBg = G_addSp(self.bgLayer, ccp(G_SW/2,rH), "ac_lzjs_rankInfoBg.png", {anchorCcp=ccp(0.5,0), childNum=1})
    self.rankInfoBg = rankInfoBg

    local rankNumBg = G_addSp(rankInfoBg, ccp(58, G_getH(rankInfoBg)/2), "ac_lzjs_rankNumBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local rankNum
    local nameStr = ""
    local contributeValue = 0
    local rankNeed = 0
    if self.selectedTabIndex == 0 then -- 个人排行
        local rankInfo = acLzjsVoApi:getPersonalRankData(self.selectStage)
        rankNum = rankInfo and rankInfo[4] or nil -- 排名值
        nameStr = G_getShowNameForGm(playerVoApi:getUid(), playerVoApi:getPlayerName())
        contributeValue = rankInfo and rankInfo[3] or 0 -- 贡献值
        rankNeed = acLzjsVoApi:getAcCfg("pRankScoreLimit")
    else -- 军团排行
        local rankInfo = acLzjsVoApi:getAllianceRankData(self.selectStage)
        if allianceVoApi:isHasAlliance() then
            local allianceVo=allianceVoApi:getSelfAlliance()
            nameStr=allianceVo.name
        else
            nameStr=getlocal("ac_zlcb_wjt")
        end

        rankNum = rankInfo and rankInfo[4] or nil -- 排名值
        contributeValue = rankInfo and rankInfo[3] or 0 -- 贡献值
        rankNeed = acLzjsVoApi:getAcCfg("aRankDistanceLimit")
    end
    -- 排名
    if rankNum and contributeValue >= rankNeed then
        if(rankNum < 4)then
            G_addSp(rankNumBg, getCenterPoint(rankNumBg), "common_rank"..rankNum.."Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
        else
            G_addLb(rankNumBg, getCenterPoint(rankNumBg), rankNum, 20, {anchorCcp=ccp(0.5,0.5)})
        end
    else
        G_addWrapLb(rankNumBg, getCenterPoint(rankNumBg), getlocal("dimensionalWar_out_of_rank"), G_getLS(20, 18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 1})
    end

    -- 头像
    if self.selectedTabIndex == 0 then -- 个人头像
        local headID = playerVoApi:getPic()
        local photoBoxAdd = playerVoApi:getPicOther()
        local photoBox = photoBoxAdd[1] or ""
        local photoAdd = photoBoxAdd[2] or ""

        local photoSp = playerVoApi:getPlayerPhotoSpGroup(headID,{photoBox,photoAdd},"Icon_BG.png",nil)
        photoSp:setScale(65/G_getW(photoSp))
        photoSp:setAnchorPoint(ccp(0, 0.5))
        photoSp:setPosition(ccp(85, G_getH(rankNumBg)/2))
        rankNumBg:addChild(photoSp, 2)
    end

    -- 名字
    local nameLb = G_addLb(rankInfoBg, ccp(343, G_getH(rankInfoBg)/2), nameStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
    if self.selectedTabIndex == 1 then
        nameLb:setPositionX(G_getW(rankInfoBg)/2 - 30)
    end
    -- 贡献值
    local contributeLb = G_addLb(rankInfoBg, ccp(513, G_getH(rankInfoBg)/2), FormatNumber(contributeValue), 20, {anchorCcp=ccp(0.5, 0.5)})

end

function acLzjsRankDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end

    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acLzjsRankDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acLzjsRankDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acLzjsRankDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acLzjsRankTab1:new()
        elseif(tabType==2)then
            tab=acLzjsRankTab2:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end

    self:updateUI()
end

function acLzjsRankDialog:tick()
    local acVo = acLzjsVoApi:getAcVo()
    if acVo==nil or activityVoApi:isStart(acVo)==false then
        self:close()
        do return end
    end

    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end

    if self.timeLabel and tolua.cast(self.timeLabel, "CCLabelTTF") then
        local timeStr = ""
        local curStage, stageLeftTime = acLzjsVoApi:getCurStageNum()
        
        if self.selectStage and self.selectStage == curStage and stageLeftTime > 0 then -- 当前阶段
            timeStr = getlocal("ac_lzjs_lb_stageEndLeft", {GetTimeStrForFleetSlot(stageLeftTime)})
        else
            -- local stageSt, stageEt = acLzjsVoApi:getTimeRangeByStage(self.selectStage)
            timeStr = activityVoApi:getActivityTimeStr(acVo.et - 86400, acVo.et)
        end
        self.timeLabel:setString(timeStr)
    end
end

function acLzjsRankDialog:updateUI()
    self:refreshSwitchBtn()
    self:refreshBotRankInfo()
    -- 刷新两个页签的排行数据
    for i=1, 2 do
        if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
            self["acTab"..i]:updateUI()
        end
    end
end

function acLzjsRankDialog:dispose()
    self.layerNum = nil
    G_rp("public/acBbw/acBbwImages2021")

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end