-- 万人团购
acWrtgDialog=commonDialog:new()

function acWrtgDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
   
    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")
    return nc
end

function acWrtgDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local bannerHeight = 250
    local vo = acWrtgVoApi:getAcVo()

    if vo and vo.version == 3 then
        self:resetTabV3()
        do return end
    end

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-80-bannerHeight+30)
        if G_isIphone5()==true or G_isIphoneX() == true then
            tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80-bannerHeight)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.contentPosY = self.bgSize.height-90-bannerHeight
    if G_isIphone5()==true or G_isIphoneX() == true then
        self.contentPosY = self.bgSize.height-90-80-bannerHeight
    end
end

function acWrtgDialog:resetTabV3()
    local btnW1=298
    local midW1=5
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local bannerHeight = 202

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80-bannerHeight)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.contentPosY = self.bgSize.height-80-bannerHeight-60
end

function acWrtgDialog:getTabBtnPic(tabNum)
    return "tabBtnBig.png","tabBtnBig_Selected.png"
end

function acWrtgDialog:refreshRedBg()
    local show_tab2=acWrtgVoApi:canReward_tab2()
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acWrtgDialog:initTableView()
    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
    end
    acWrtgVoApi:requestInitData(refreshFunc)
end

function acWrtgDialog:initContent()
    if self.bgLayer == nil then
        do return end
    end
    local sy=G_VisibleSizeHeight-100
    local fontSize = G_getLS(20, 18)
    self:initBanner()

    -- 活动时间
    local timeStr1 = acWrtgVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 12})
    
    -- 领钻石时间
    -- local timeStr2 = acWrtgVoApi:getTimeStr1()
    -- G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, timeLabel1:getPositionY() - G_getH(timeLabel1)), getlocal("ac_znjy_lb1").." : "..timeStr2, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 12})
    
    local vo = acWrtgVoApi:getAcVo()
    -- i
    if vo and vo.version == 1 then
        G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 4, "ac_wrtg_info", {childNum=12, btnPic="yellow_info_btn.png", btnPicDown="yellow_info_btnDown.png", anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {vo.acCfg.GemScore[1], vo.acCfg.GemScore[2]}}})
    else
        G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 4, "ac_wrtg_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {vo.acCfg.GemScore[1], vo.acCfg.GemScore[2]}}})
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

-- banner
function acWrtgDialog:initBanner()
    local vo = acWrtgVoApi:getAcVo()
    local acAppear = 1
    if vo and vo.version then
        acAppear = vo.version
    end

    local sy=G_VisibleSizeHeight - 85
    local bkgStr = "public/acWrtg/ac_wrtg_banner_Bkg1.jpg"
    if G_isIphone5()==true or G_isIphoneX() == true then
        bkgStr = "public/acWrtg/ac_wrtg_banner_Bkg.png"
    end
    if acAppear == 2 then
        bkgStr = "public/acWrtg/ac_wrtg_banner_Bkg1_v2.jpg"
        if G_isIphone5()==true or G_isIphoneX() == true then
            bkgStr = "public/acWrtg/ac_wrtg_banner_Bkg_v2.jpg"
        end
    elseif acAppear == 3 then
        bkgStr = "public/acWrtg/ac_wrtg_banner_Bkg_v3.png"
    end
    local bannerBkg = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), childNum=11})

    -- 差价返还 
    if acAppear == 1 then
        local sp1 = G_addScale9Sp(bannerBkg, ccp(G_getW(bannerBkg)/2, 0), "ac_wrtg_bannerTxtBg.png", CCRect(14,45,1,1), CCSizeMake(G_getW(bannerBkg), 45), {anchorCcp=ccp(0.5, 0), childNum=3})
        local lb1 = G_addWrapLb(sp1, ccp(G_getW(sp1)/2, 5), getlocal("ac_wrtg_lb10"), G_getLS(22, 20), G_getW(bannerBkg) - 20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=2})
        local line = G_addSp(sp1, ccp(G_getW(sp1)/2, 35), "ac_wrtg_line.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addWrapLb(sp1, ccp(G_getW(sp1)/2, line:getPositionY() + 5), getlocal("ac_wrtg_lb9"), G_getLS(20, 18), G_getW(bannerBkg) - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_ColorYellowTask, childNum=2})
    elseif acAppear == 2 then
        local sp1 = G_addScale9Sp(bannerBkg, ccp(120, 130), "ac_wrtg_v2_banner_pp.png", CCRect(86,34,1,1), CCSizeMake(190, 100), {anchorCcp=ccp(0, 1), childNum=3})
        local lb1 = G_addWrapLb(sp1, ccp(G_getW(sp1)/2, 45), getlocal("ac_wrtg_lb10"), G_getLS(22, 18), G_getW(sp1) - 10, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=2})
        G_addWrapLb(sp1, ccp(G_getW(sp1)/2, 50), getlocal("ac_wrtg_lb9"), G_getLS(20, 16), G_getW(sp1) - 10, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(183, 247, 255), childNum=2})
    elseif acAppear == 3 then
        local lb1 = G_addWrapLb(bannerBkg, ccp(G_getW(bannerBkg)/2, 5), getlocal("ac_wrtg_lb10"), G_getLS(22, 18), G_getW(bannerBkg) - 10, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=2, fColor=ccc3(183, 247, 255)})
        G_addWrapLb(bannerBkg, ccp(G_getW(bannerBkg)/2, lb1:getPositionY() + G_getH(lb1)), getlocal("ac_wrtg_lb9"), G_getLS(20, 16), G_getW(bannerBkg) - 10, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(183, 247, 255), childNum=2})
    end
end

function acWrtgDialog:tabClick(idx,isEffect)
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

function acWrtgDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acWrtgDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acWrtgDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acWrtgTab1:new()
        elseif(tabType==2)then
            tab=acWrtgTab2:new()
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

function acWrtgDialog:tick()
    
    if acWrtgVoApi:acIsStop()==true then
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

function acWrtgDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acWrtgDialog:dispose()
    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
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

    self.curScoreLb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end


