-- 活动云春游 
acYcyDialog=commonDialog:new()

function acYcyDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil

    nc.selectedTabIndex = tabIdx or 0

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:addPlist("public/acYcy/acYcyImage.plist")
    spriteController:addTexture("public/acYcy/acYcyImage.png")

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    local vo=acYcyVoApi:getAcVo()
	if vo and vo.version and vo.version>=2 then
        G_ap("public/acYcy/acYcyImageV2", 1)
    end

    return nc
end

function acYcyDialog:loadingData()
    local function requestCallBack()
        self:initContent()
        self.initFlag = true
        if self.stopShowFlag==true then
            self:getDataByType()
        end
    end
    acYcyVoApi:requestInitData(requestCallBack)
end

function acYcyDialog:initContent()
    local index=0
    local tabHeight=0
    local acVo = acYcyVoApi:getAcVo()
    if acVo.version > 2 then
        for k,v in pairs(self.allTabs) do
            local tabBtnItem = v
            if index==0 then
                tabBtnItem:setPosition(111,G_SH-110)
            elseif index==1 then
                tabBtnItem:setPosition(320,G_SH-110)
            elseif index==2 then
                tabBtnItem:setPosition(529,G_SH-110)
            end
            if index==self.selectedTabIndex then
                tabBtnItem:setEnabled(false)
            end
            index=index+1
        end
    else
        for k,v in pairs(self.allTabs) do
            local tabBtnItem = v
            if index==0 then
                tabBtnItem:setPosition(111,acYcyVoApi:getTopPosY()-tabBtnItem:getContentSize().height/2)
            elseif index==1 then
                tabBtnItem:setPosition(320,acYcyVoApi:getTopPosY()-tabBtnItem:getContentSize().height/2)
            elseif index==2 then
                tabBtnItem:setPosition(529,acYcyVoApi:getTopPosY()-tabBtnItem:getContentSize().height/2)
            end
            if index==self.selectedTabIndex then
                tabBtnItem:setEnabled(false)
            end
            index=index+1
        end
    end
    

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local tempPosY = 0
    local topDescBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function()end)
    topDescBg:setTouchPriority(-(self.layerNum-1)*20-1)
    topDescBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-22, 120))
    topDescBg:setAnchorPoint(ccp(0.5,1))
    topDescBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    if acVo.version > 2 then
        topDescBg:setOpacity(0)
        tempPosY=45
    end
    self.bgLayer:addChild(topDescBg,50)

    local st,et = acYcyVoApi:getOpenDate()

    local activeTimeLb = G_addWrapLb(topDescBg, ccp(G_SW/2,G_getH(topDescBg)-5+2), getlocal("activity_timeLabel"), G_getLS(20,18), 400, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(topDescBg, ccp(G_getPx(activeTimeLb),G_getH(topDescBg)-5-2), activityVoApi:getActivityTimeStr(st, et), G_getLS(20,18), 400, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

    -- 活动时间
    -- local timeLb1 = G_addLb(topDescBg, ccp(G_getW(topDescBg)*0.5, G_getH(topDescBg)-5), getlocal("activity_timeLabel"), G_getLS(20,16), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 时间字符串
    -- local acTimeStr = getlocal("activity_timeLabel") .. ":" .. G_getDataTimeStr(st,true,true).." ~ "..G_getDataTimeStr(et,true,true)
    -- local timeLb2 = G_addLb(topDescBg, ccp(G_getW(topDescBg)*0.5, G_getH(topDescBg)-5), acTimeStr, G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    -- timeLb1:setColor(G_PropertyColor23)
    -- timeLb2:setColor(G_PropertyColor23)
    local descStr = getlocal("acYcy_desc")
    if acVo and acVo.version and acVo.version > 1 then
        descStr = getlocal("acYcy_desc_v"..acVo.version)
    end

    local desTv = G_LabelTableView(CCSizeMake(topDescBg:getContentSize().width-30, G_getH(topDescBg)-5-2 - 20 - 15),descStr,G_getLS(20,16),kCCTextAlignmentLeft,ccc3(165,237,246))
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(15,10)
    topDescBg:addChild(desTv)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    desTv:setMaxDisToBottomOrTop(50)

    -- i
    self:addInfoBtn(topDescBg, ccp(topDescBg:getContentSize().width-20,G_getH(topDescBg)-5))
end

-- i
function acYcyDialog:addInfoBtn(parent, pos)
    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local sd=smallDialog:new()
        -- local tabStr={}
        -- for i=lbNum,1,-1 do
        --     table.insert(tabStr,"\n")
        --     table.insert(tabStr,getlocal(lbStr..i..vStr,paramTb and paramTb[i] or {}))
        -- end
        -- table.insert(tabStr,"\n")
        local acCfg = acYcyVoApi:getCfg()
        local acVo = acYcyVoApi:getAcVo()
        local tabStr = {
            "\n",
            getlocal("acYcy_info4",{acCfg.memberLimit}),
            "\n",
            getlocal("acYcy_info3",{acCfg.exchangeNeed}),
            "\n",
            getlocal("acYcy_info2"),
            "\n",
            getlocal("acYcy_info1"),
            "\n",
        }
        if acVo and acVo.version and acVo.version > 1 then
            tabStr = {
                "\n",
                getlocal("acYcy_info4_v"..acVo.version,{acCfg.memberLimit}),
                "\n",
                getlocal("acYcy_info3_v"..acVo.version,{acCfg.exchangeNeed}),
                "\n",
                getlocal("acYcy_info2_v"..acVo.version),
                "\n",
                getlocal("acYcy_info1_v"..acVo.version),
                "\n",
            }
        end

        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(22,18),nil,nil,nil,isRich)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end

    G_addBtn(parent, self.layerNum, pos, nil, "new_info_btn.png", "new_info_btn_down.png", touch, {childNum=1, touchNum=6, anchorCcp=ccp(1,0.5)})
end

function acYcyDialog:tabClick(idx)
    if acYcyVoApi:checkHasAlliance()==false then
        do return end
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorSelected)
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorUnselected)
        end
    end
    self:getDataByType(idx+1)
    self:tabClickColor(idx)
end

function acYcyDialog:tabClickColor(idx)

end

function acYcyDialog:getDataByType(type)
    if self.initFlag~=true then
        self.stopShowFlag = true
        do return end
    end
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type==1) then
        if self.tab1==nil then
            local acVo = acYcyVoApi:getAcVo()
            if acVo.version==nil or acVo.version== 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1"
                self.tab1=acYcyDialogTab1:new()
            elseif acVo and acVo.version and acVo.version == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1_v2"
                self.tab1=acYcyDialogTab1_v2:new()
            elseif acVo and acVo.version and acVo.version == 3 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1_v3"
                self.tab1=acYcyDialogTab1_v3:new()
            elseif acVo and acVo.version and acVo.version == 4 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1_v4"
                self.tab1=acYcyDialogTab1_v4:new()
            elseif acVo and acVo.version and acVo.version == 5 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1_v5"
                self.tab1=acYcyDialogTab1_v5:new()
            elseif acVo and acVo.version and acVo.version == 6 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1_v6"
                self.tab1=acYcyDialogTab1_v6:new()
            else -- version7及以上已经在acYcyDialogTab1_v7中处理，单纯换图片的换皮不需要再新加lua文件了!
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab1_v7"
                self.tab1=acYcyDialogTab1_v7:new()
            end
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex==0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab2"
            self.tab2=acYcyDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    elseif(type==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyDialogTab3"
            self.tab3=acYcyDialogTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
            if(self.selectedTabIndex==2)then
                self:switchTab(3)
            end
        else
            self:switchTab(3)
        end
    end
end

function acYcyDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
            if i==3 and self.tab3.refreshTv then
                self.tab3:refreshTv()
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acYcyDialog:refreshTabRedPoint()
    if self.initFlag~=true then
        do return end
    end
    -- 是否有任务可以领奖
    if acYcyVoApi:getTaskCanReward()>0 then
        self:setTipsVisibleByIdx(true,2,acYcyVoApi:getTaskCanReward())
    else
        self:setTipsVisibleByIdx(false,2,0)
    end
    local rewardNum = acYcyVoApi:getCanReward(1) + acYcyVoApi:getCanReward(2)
    -- 是否有奖励可以领取
    if rewardNum>0 then
        self:setTipsVisibleByIdx(true,3,rewardNum)
    else
        self:setTipsVisibleByIdx(false,3,0)
    end
end

function acYcyDialog:tick()
    self:refreshTabRedPoint()
    for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function acYcyDialog:dispose()

	for i=1,3 do
		if (self["tab"..i]~=nil and self["tab"..i].dispose) then
			self["tab"..i]:dispose()
		end
	end
    self.tab1=nil
	self.tab2=nil
    self.tab3=nil
    self.layerTab1=nil
	self.layerTab2=nil
    self.layerTab3=nil

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:removePlist("public/acYcy/acYcyImage.plist")
    spriteController:removeTexture("public/acYcy/acYcyImage.png")

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")

    local vo=acYcyVoApi:getAcVo()
	if vo and vo.version and vo.version>=2 then
        G_rp("public/acYcy/acYcyImageV2", 1)
    end
end
