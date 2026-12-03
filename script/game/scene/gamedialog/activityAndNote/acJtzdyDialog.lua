
-- 活动 军团总动员
acJtzdyDialog=commonDialog:new()

function acJtzdyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.tab4=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil

    nc.selectedTabIndex = 0
    nc.titleSize = 23
    nc.tabDisplayType = "useBigTabPic"

    G_ap("public/acJtzdy/acJtzdyImage")
    G_ap("public/acJtzdy/acJtzdyImage2")
    return nc
end

function acJtzdyDialog:getHeight()
    return G_SH-370
end

function acJtzdyDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(85,G_SH-330)
        elseif index==1 then
            tabBtnItem:setPosition(241,G_SH-330)
        elseif index==2 then
            tabBtnItem:setPosition(399,G_SH-330)
        else
            tabBtnItem:setPosition(555,G_SH-330)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

function acJtzdyDialog:initTopContent()

    local vo=acJtzdyVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, acJtzdyVoApi:getTaskEndTime())
    G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-110),getlocal("activity_timeLabel").."\n"..timeStr,20,{anchorCcp=ccp(0.5,0.5), childNum=2})

    local paramTb={nil,nil,{acJtzdyVoApi:getBuyFreeTimes()},nil,nil,{acJtzdyVoApi:getCfg("pRankScoreLimit")},{acJtzdyVoApi:getCfg("stageList")[acJtzdyVoApi:getStage()].rankScoreLimit}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-110), 7, "ac_jtzdy_info",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=2})

    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "acJtzdy_banner.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    local allianceFlagInfo = allianceFlagVoApi:getCurFlagType()
    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceFlagInfo[1],allianceFlagInfo[2],allianceFlagInfo[3],allianceFlagInfo[4])
    allianceSp:setAnchorPoint(ccp(0.5, 0.5))
    allianceSp:setPosition(110,G_SH-200)
    allianceSp:setScale(0.5)
    self.bgLayer:addChild(allianceSp, 2)

    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
    allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
    allianceSp:addChild(allianceIcon,1)

    G_addSp(allianceSp, ccp(G_getW(allianceSp)/2, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true,anchorCcp=ccp(0.5, 1), childNum=-1})

    local barPosX,barPosY = G_getPx(allianceSp), G_getPy(allianceSp)-G_getH(allianceSp)*0.5/2+5
    self.scoreLb = G_addWrapLb(self.bgLayer, ccp(barPosX, barPosY-10), getlocal("ac_jtzdy_scoreLv",{G_LV()..acJtzdyVoApi:getLevel()}), G_getLS(18,16), 220, {anchorCcp=ccp(0.5,1), childNum=3, lbType="center", lbTypeV="top"})
    self.scoreProBar = AddProgramTimer(self.bgLayer,ccp(barPosX, barPosY),211,222,"","acJtzdy_lvBarBg.png","acJtzdy_lvBar.png",233,nil,nil,nil,18,3)
    self.scoreProBarLb = tolua.cast(self.scoreProBar:getChildByTag(222), "CCLabelTTF")
    self:refreshTopContent()

    local startPosX = 360
    local startPosY1,startPosY2 = G_SH - 168, G_SH - 227
    G_addWrapLb(self.bgLayer, ccp(293, startPosY1), getlocal("alliance_war_personal"), G_getLS(20,16), 80, {fColor=ccc3(49,88,129), anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    G_addWrapLb(self.bgLayer, ccp(293, startPosY2), getlocal("alliance_list_scene_name"), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    self.pScoreLb = G_addWrapLb(self.bgLayer, ccp(startPosX, startPosY1+1), getlocal("serverwar_reward_desc2",{acJtzdyVoApi:getScoreP()}), G_getLS(20,16), 200, {fColor=ccc3(49,88,129), anchorCcp=ccp(0,0), childNum=3, lbType="left", lbTypeV="bottom"})
    self.pRankLb = G_addWrapLb(self.bgLayer, ccp(startPosX, startPosY1-1), getlocal("shanBattle_rank",{acJtzdyVoApi:getRankPStr()}), G_getLS(20,16), 200, {fColor=ccc3(49,88,129), anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
    self.aScoreLb = G_addWrapLb(self.bgLayer, ccp(startPosX, startPosY2+1), getlocal("serverwar_reward_desc2",{acJtzdyVoApi:getScoreA()}), G_getLS(20,16), 200, {anchorCcp=ccp(0,0), childNum=3, lbType="left", lbTypeV="bottom"})
    self.aRankLb = G_addLb(self.bgLayer,ccp(startPosX, startPosY2-1),acJtzdyVoApi:getRankAStr(),G_getLS(20,16),{anchorCcp=ccp(0,1), childNum=3})
    if allianceVoApi:getSelfAlliance() == nil then
        self.aScoreLb:setString(getlocal("email_zanwu"))
        self.aScoreLb:setPositionY(self.aScoreLb:getPositionY()-12)
        self.aRankLb:setString("")
    else
        if acJtzdyVoApi:getRankA()>0 then
            local arrowPic = "acJtzdy_rankArrow"..acJtzdyVoApi:getStagePredict(acJtzdyVoApi:getRankA(),acJtzdyVoApi:getStage(),acJtzdyVoApi:getScoreA())..".png"
            self.aRankPredictSp = G_addSp(self.bgLayer, ccp(G_getPx(self.aRankLb)+G_getW(self.aRankLb)+5, G_getPy(self.aRankLb)-G_getH(self.aRankLb)/2), arrowPic, {noTouch=true, anchorCcp=ccp(0,0.5), childNum=3})
        end
    end


    local function clickStageHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acJtzdyVoApi:showStageInfo(self.layerNum+1,self)
    end
    G_addSp(self.bgLayer, ccp(barPosX+G_getW(allianceSp)/2*0.5,G_getPy(allianceSp)+G_getH(allianceSp)/2*0.5), "acJtzdy_stage"..acJtzdyVoApi:getStage()..".png", {scale=0.3,callFun=clickStageHandler,anchorCcp=ccp(0.5, 0.5),childNum=10,layerNum=self.layerNum,touchNum=6})

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,self:getHeight()-50)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
end

function acJtzdyDialog:refreshTopContent()
    local curExp, maxExp = acJtzdyVoApi:getLvExp()
    if maxExp > 0 then
        if G_isNull(self.scoreProBar) == false then
            self.scoreProBar:setPercentage(curExp/maxExp*100)
        end
        if G_isNull(self.scoreProBarLb) == false then
            self.scoreProBarLb:setString(getlocal("ac_redbagback_lb3",{curExp, maxExp}))
        end
    else
        if G_isNull(self.scoreProBar) == false then
            self.scoreProBar:setPercentage(100)
        end
        if G_isNull(self.scoreProBarLb) == false then
            self.scoreProBarLb:setString(getlocal("donatePointMax"))
        end
    end
    if G_isNull(self.scoreLb) == false then
        self.scoreLb:setString(getlocal("ac_jtzdy_scoreLv",{G_LV()..acJtzdyVoApi:getLevel()}))
    end
    if G_isNull(self.pScoreLb) == false then
        self.pScoreLb:setString(getlocal("serverwar_reward_desc2",{acJtzdyVoApi:getScoreP()}))
    end
    if G_isNull(self.pRankLb) == false then
        self.pRankLb:setString(getlocal("shanBattle_rank",{acJtzdyVoApi:getRankPStr()}))
    end
    if allianceVoApi:getSelfAlliance() then
        if G_isNull(self.aScoreLb) == false then
            self.aScoreLb:setString(getlocal("serverwar_reward_desc2",{acJtzdyVoApi:getScoreA()}))
        end
        if G_isNull(self.aRankLb) == false then
            self.aRankLb:setString(acJtzdyVoApi:getRankAStr())
            if acJtzdyVoApi:getRankA()>0 then
                local arrowPic = "acJtzdy_rankArrow"..acJtzdyVoApi:getStagePredict(acJtzdyVoApi:getRankA(),acJtzdyVoApi:getStage(),acJtzdyVoApi:getScoreA())..".png"
                if self.aRankPredictSp == nil then
                    self.aRankPredictSp = G_addSp(self.bgLayer, ccp(G_getPx(self.aRankLb)+G_getW(self.aRankLb)+5, G_getPy(self.aRankLb)-G_getH(self.aRankLb)/2), arrowPic, {noTouch=true, anchorCcp=ccp(0,0.5), childNum=3})
                else
                    if G_isNull(self.aRankPredictSp) == false then
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(arrowPic)
                        self.aRankPredictSp:setDisplayFrame(frame)
                    end
                end
                if self.aRankPredictSp and G_isNull(self.aRankPredictSp) == false then
                    self.aRankPredictSp:setPosition(ccp(G_getPx(self.aRankLb)+G_getW(self.aRankLb)+5, G_getPy(self.aRankLb)-G_getH(self.aRankLb)/2))
                end
            end
        end
    end
end

function acJtzdyDialog:initTableView()
    local function requestCallBack()
        self:initTopContent()
        self:tabClick(0)
        base:addNeedRefresh(self)
    end
    acJtzdyVoApi:requestInit(requestCallBack)
end

function acJtzdyDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx+1)
end

function acJtzdyDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyDialogTab1"
            self.tab1=acJtzdyDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showDialog()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyDialogTab2"
                self.tab2=acJtzdyDialogTab2:new()
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            acJtzdyVoApi:requestRankList(showDialog)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            local function showDialog()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyDialogTab3"
                self.tab3=acJtzdyDialogTab3:new()
                self.layerTab3=self.tab3:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab3)
            end
            acJtzdyVoApi:requestRankList(showDialog)
        end
    elseif(tabType==4)then
        if(self.tab4==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyDialogTab4"
            self.tab4=acJtzdyDialogTab4:new()
            self.layerTab4=self.tab4:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab4)
        end
    end

    for i=1,4 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acJtzdyDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end

    for i=1,4 do
        if (self["tab"..i]~=nil and self["tab"..i].tick) then
            self["tab"..i]:tick()
        end
    end

    self:setNewIconTipVisibleByIdx(acJtzdyVoApi:checkHasTaskCanRewrad(), 1)
    self:setNewIconTipVisibleByIdx(acJtzdyVoApi:checkHasLvCanReward(), 4)
end

function acJtzdyDialog:dispose()

    base:removeFromNeedRefresh(self)

    for i=1,4 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    acJtzdyVoApi:clearRankList()

    self.tab1=nil
    self.tab2=nil
    self.tab3=nil
    self.tab4=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil
    self.bgLayer = nil
    self = nil

    G_rp("public/acJtzdy/acJtzdyImage")
    G_rp("public/acJtzdy/acJtzdyImage2")
end
