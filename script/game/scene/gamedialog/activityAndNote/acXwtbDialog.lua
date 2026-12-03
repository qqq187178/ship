-- 旋涡探宝
acXwtbDialog=commonDialog:new()

function acXwtbDialog:new(tabIndex)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    nc.selectedTabIndex = tabIndex or 0
    self.__index=self
   
    G_ap("public/acTthq/acTthqImage")
    G_ap("public/acXwtb/acXwtb", 1)
    G_ap("public/acXwtb/acXwtb2")
    G_ap("public/achhjj", 1)
    G_ap("public/acyhhz", 1)
    G_ap("public/acjtczyl", 1)

    return nc
end

function acXwtbDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local acVo=acXwtbVoApi:getAcVo()
    if (G_isIphone5() == true or G_isIphoneX() == true) then
        self.bannerHeight = acVo.appear == 2 and 235 or 216
    else
        self.bannerHeight = 60
    end

    self.contentPosY = self.bgSize.height-80-80-self.bannerHeight
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-40-80-self.bannerHeight)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acXwtbDialog:getTabBtnPic(tabNum)
    return "tabBtnBig.png","tabBtnBig_Selected.png"
end

function acXwtbDialog:refreshRedBg()
    local show_tab2=acXwtbVoApi:canReward_tab2()
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acXwtbDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xwtb then
            acXwtbVoApi:updateData(sData.data.xwtb) 
            self:initContent()
            self:refreshRedBg()
        end
    end
    socketHelper:xwtb_refresh(realSwitchSubTab)
end

function acXwtbDialog:initContent()
    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)
    local acVo=acXwtbVoApi:getAcVo()
    if G_isIphone5() == true or G_isIphoneX() == true then
        self:initBanner()
    end

    -- 活动时间
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy - 5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_VisibleSizeWidth - 40 , 60), {anchorCcp=ccp(0.5,1)} )
    local infoKey = "ac_xwtb_info"
    local infoCount = 4
    local paramTb = {}
    if acVo.appear == 2 then
        timebg:setOpacity(0)
        infoKey = "ac_xwtb"..acVo.appear.."_info"
        infoCount = 5
    else
        -- 是不是有秘宝层
        if acXwtbVoApi:checkHasSuperRewardLayer() == true then
            infoCount = 5
            paramTb = {{},{},{},{},{acVo.acCfg.giftPerFloor}}
        end
    end
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acXwtbVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), infoCount, infoKey, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb=paramTb})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(self.selectedTabIndex)
end

-- banner
function acXwtbDialog:initBanner()
    local sy=G_VisibleSizeHeight-85
	local acVo=acXwtbVoApi:getAcVo()
    local bkgStr = "public/acXwtb/ac_xwtb_banner_Bkg.jpg"
    if acVo.appear == 2 then
        bkgStr = "public/acXwtb/ac_xwtb_banner_Bkg2.jpg"
    end
	local bkg = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=1})

    if acVo.appear == 2 then -- 道具数量展示
        local propData = FormatItem(acVo.acCfg.drawProp)[1]
        local itemBg = G_addSp(bkg, ccp(G_getW(bkg) - 30, 10), "ac_xwtb2_propCountBg.png", {anchorCcp=ccp(1, 0), childNum=1})
        -- 道具数量展示
        local itemNumStr = acVo.p
        local itemIcon = G_getItemIcon(propData, 45, false, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(5, G_getH(itemBg)/2)
        itemBg:addChild(itemIcon, 2)
        local itemNumLb = G_addLb(itemBg, ccp(50, G_getH(itemBg)/2), "x"..itemNumStr, 20, {anchorCcp=ccp(0, 0.5), childNum=2})

        -- 加号（道具获取途径）
        local function addProp()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            acXwtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "xwtb")
        end
        G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg), G_getH(itemBg)/2), "", "ac_xwtb2_btnAdd.png", "ac_xwtb2_btnAdd.png", addProp, {anchorCcp=ccp(1, 0.5), touchNum = 5, childNum=2})

        self.itemNumLb = itemNumLb
    end
end

function acXwtbDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        if idx==0 then
            local allGetLimit = acXwtbVoApi:checkAllGetLimit()
            if allGetLimit == false then -- 还有大奖没选
                self:showRewardDialog()
            end
        end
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

function acXwtbDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acXwtbDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acXwtbDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acXwtbTab1:new()
        elseif(tabType==2)then
            tab=acXwtbTab2:new()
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
end

-- 选择大奖的弹板
function acXwtbDialog:showRewardDialog()
    local vo=acXwtbVoApi:getAcVo()

    local function sureFun(tag)
        if tag == nil then
            do return end
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xwtb then
                acXwtbVoApi:updateData(sData.data.xwtb) 
                self:update()
            end
        end
        socketHelper:xwtb_action(1, tag, realSwitchSubTab) -- 选择奖励的
    end
    if acXwtbVoApi:checkHasChoosed() == false then -- 当前没选择大奖
        if acXwtbVoApi:checkHasSuperRewardLayer() == false then
            acXwtbVoApi:showSelectRewardSD(self.layerNum+1, CCSizeMake(600, 690), sureFun)
        else
            acXwtbVoApi:showSelectRewardWithTabSD(self.layerNum+1, sureFun)
        end
    end
end

function acXwtbDialog:tick()
    if acXwtbVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acXwtbDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acXwtbDialog:refreshIconTipVisible()
end

function acXwtbDialog:dispose()
    G_rp("public/acTthq/acTthqImage")
    G_rp("public/acXwtb/acXwtb", 1)
    G_rp("public/acXwtb/acXwtb2")
    G_rp("public/achhjj", 1)
    G_rp("public/acyhhz", 1)
    G_rp("public/acjtczyl", 1)
    
    self.bannerHeight = nil
    self.layerNum = nil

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

    self.itemNumLb=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end


