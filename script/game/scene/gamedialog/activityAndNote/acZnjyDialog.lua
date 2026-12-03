-- 周年集运
acZnjyDialog=commonDialog:new()

function acZnjyDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    self.bannerHeight = 315
    G_ap("public/acZnjy/acZnjy",1)
    G_ap("public/acjtczyl",1)
    G_ap("public/acZnjy/acZnjy2",1)
    spriteController:addPlist("public/newYearImages_2021/newYearImages_2021.plist")
    spriteController:addTexture("public/newYearImages_2021/newYearImages_2021.png")

    return nc
end

function acZnjyDialog:resetTab()
    local vo=acZnjyVoApi:getAcVo()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)

    self.contentPosY = self.bgSize.height-80-80-self.bannerHeight
    if vo.appear == 2 then
        self.contentPosY = G_SH - 460  
    elseif vo.appear == 3 then
        self.contentPosY = G_SH - 655  
    elseif vo.appear == 4 then
        self.contentPosY = G_SH - 645
    elseif vo.appear == 5 then
        self.contentPosY = G_SH - 645
    elseif vo.appear == 6 then
        self.contentPosY = G_SH - 645
    end
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80-self.bannerHeight)
        if vo.appear == 2 then
            tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-75-self.bannerHeight)
        elseif vo.appear == 3 or vo.appear == 4 then
            tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-75)
        elseif vo.appear == 5 or vo.appear == 6 then
            tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-75)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acZnjyDialog:getTabBtnPic(tabNum)
    local vo=acZnjyVoApi:getAcVo()
    local btnPic1, btnPic2 = "tabBtnBig.png","tabBtnBig_Selected.png"
    if vo.appear == 2 then
        btnPic1, btnPic2 = "newYear_btn_2021.jpg","newYear_btn_2021_down.jpg"
    end
    return btnPic1, btnPic2
end

function acZnjyDialog:refreshRedBg()
    local show_tab2=acZnjyVoApi:canReward_tab2()
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acZnjyDialog:initTableView()
    local vo=acZnjyVoApi:getAcVo()
    if vo.appear == 2 then
        if self.closeBtnItem then
            self.closeBtnItem:setVisible(false)
            self.closeBtnItem:setEnabled(false)
        end
        -- 标题背景
        local function nilFunc()
        end
        local titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1, callFun=nilFunc, touchNum=4, layerNum=self.layerNum})
    
        -- 关闭按钮
        local function close()
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
        local closeBtnItem = GetButtonItem("ac_newYear2021_closeBtn.png", "ac_newYear2021_closeBtn.png", "ac_newYear2021_closeBtn.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,0.5))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 25, G_getH(titleBg)/2))
        titleBg:addChild(self.closeBtn, 3)

        -- 标题颜色
        self.titleLabel:setColor(ccc3(255, 231, 183))

        -- 底图
        G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "ac_newYear2021_contentBg.png", CCRect(320,295,1,1), CCSizeMake(G_SW , G_SH - 312 - 85), {anchorCcp=ccp(0.5, 0), childNum=1})
    end

    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
    end
    acZnjyVoApi:requestInitData(refreshFunc)
end

function acZnjyDialog:initContent()
    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)
    self:initBanner()
    local vo=acZnjyVoApi:getAcVo()
    if vo.appear == 3 then
        sy=G_VisibleSizeHeight-160
    elseif  vo.appear == 4 then
        sy=G_VisibleSizeHeight-150
    elseif  vo.appear == 5 then
        sy=G_VisibleSizeHeight-150
    elseif  vo.appear == 6 then
        sy=G_VisibleSizeHeight-150
    end
    -- 活动时间
    local timeStr1 = acZnjyVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 12})
    
    -- 抽奖时间
    local timeStr2 = acZnjyVoApi:getTimeStr1()
    G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, timeLabel1:getPositionY() - G_getH(timeLabel1)), getlocal("ac_znjy_lb1").." : "..timeStr2, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 12})
    
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy - 20), 5, "ac_znjy_info", {childNum=12, anchorCcp=ccp(1, 1), paramTb={{}, {9999}}})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

-- banner
function acZnjyDialog:initBanner()
    local sy=G_VisibleSizeHeight-85
    local bkgStr = "public/acZnjy/ac_znjy_banner_Bkg.jpg"
    local vo = acZnjyVoApi:getAcVo()
    if vo.appear == 2 then
        sy=G_VisibleSizeHeight-80
        bkgStr = "public/acZnjy/ac_znjy_banner_v2_Bkg.jpg"
    elseif vo.appear == 3 then
        sy=G_VisibleSizeHeight - 160
        bkgStr = "public/acZnjy/ac_znjy_banner_Bkg_v3.jpg"
    elseif vo.appear == 4 then
        sy=G_VisibleSizeHeight - 150
        bkgStr = "public/acZnjy/ac_znjy_banner_Bkg_v4.jpg"
    elseif vo.appear == 5 then
        sy=G_VisibleSizeHeight - 70
        bkgStr = "public/acZnjy/ac_znjy_banner_Bkg_v5.jpg"
    elseif vo.appear == 6 then
        sy=G_VisibleSizeHeight - 70
        bkgStr = "public/acZnjy/ac_znjy_banner_Bkg_v6.jpg"
    end
	local topbg = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, childNum=11})
    if  vo.appear == 4 then
        G_addWrapLb(topbg, ccp(10, 70), getlocal("ac_znjy_high_get"), G_getLS(18,14), 150, {fColor=ccc3(255,250,235), anchorCcp=ccp(0,1), childNum=2})
        local totallb = G_addWrapLb(topbg, ccp(170, 60), getlocal("ac_znjy_totoal_pool",{6000}), G_getLS(40,26), 500, {fColor=ccc3(245,215,187), anchorCcp=ccp(0,1), childNum=2})
        totallb:setFontName("Helvetica-bold")
    end
    if  vo.appear == 5 then
        G_addWrapLb(topbg, ccp(10, 60), getlocal("ac_znjy_high_get"), G_getLS(18,14), 150, {fColor=ccc3(255,250,235), anchorCcp=ccp(0,1), childNum=2})
        local totallb = G_addWrapLb(topbg, ccp(170, 60), getlocal("ac_znjy_totoal_pool",{9999}), G_getLS(40,26), 500, {fColor=ccc3(245,215,187), anchorCcp=ccp(0,1), childNum=2})
        totallb:setFontName("Helvetica-bold")
        for i=1,4,1 do
            G_addSp(topbg,ccp(25*i,20),"ac_znjy_anonum_9.png",{anchorCcp=ccp(0.5,0.5)})
        end
        G_addSp(topbg,ccp(130,20),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    end
    if  vo.appear == 6 then
        G_addWrapLb(topbg, ccp(10, 60), getlocal("ac_znjy_high_get"), G_getLS(18,14), 150, {fColor=ccc3(255,250,235), anchorCcp=ccp(0,1), childNum=2})
        local totallb = G_addWrapLb(topbg, ccp(170, 60), getlocal("ac_znjy_totoal_pool",{7777}), G_getLS(40,26), 500, {fColor=ccc3(245,215,187), anchorCcp=ccp(0,1), childNum=2})
        totallb:setFontName("Helvetica-bold")
        for i=1,4,1 do
            G_addSp(topbg,ccp(25*i,20),"ac_znjy_anonum_9.png",{anchorCcp=ccp(0.5,0.5)})
        end
        G_addSp(topbg,ccp(130,20),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    end
end

function acZnjyDialog:tabClick(idx,isEffect)
    local vo = acZnjyVoApi:getAcVo()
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
            local lb=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if vo.appear==2 then
                if v:getTag() == self.selectedTabIndex then
                    lb:setColor(ccc3(245, 241, 171))
                else
                    lb:setColor(ccc3(139, 137, 148))
                end
            end
        end
    end
    callBack()
end

function acZnjyDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acZnjyDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acZnjyDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acZnjyTab1:new()
        elseif(tabType==2)then
            tab=acZnjyTab2:new()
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

function acZnjyDialog:tick()
    
    if acZnjyVoApi:acIsStop()==true then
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

function acZnjyDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acZnjyDialog:dispose()
    spriteController:removePlist("public/newYearImages_2021/newYearImages_2021.plist")
    spriteController:removeTexture("public/newYearImages_2021/newYearImages_2021.png")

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

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acZnjy/acZnjy",1)
    G_rp("public/acjtczyl",1)
    G_rp("public/acZnjy/acZnjy2",1)
end


