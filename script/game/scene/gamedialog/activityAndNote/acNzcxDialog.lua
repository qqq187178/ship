-- 活动 年中促销
acNzcxDialog=commonDialog:new()

function acNzcxDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    G_ap("public/acNzcx/acNzcxImage")
    return nc
end

function acNzcxDialog:resetTab()
    self.panelLineBg:setVisible(false)
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+15,self.bgSize.height-tabBtnItem:getContentSize().height/2-73)
        elseif index==1 then
            tabBtnItem:setPosition(G_VisibleSizeWidth-15-tabBtnItem:getContentSize().width/2,self.bgSize.height-tabBtnItem:getContentSize().height/2-73)
        end

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acNzcxDialog:initTableView()
    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg = CCSprite:create("public/acNzcx/acNzcx_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-145))
    self.bgLayer:addChild(bkg)

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 185), 4, "ac_nzcx_tab1_info", {paramTb = {}, anchorCcp = ccp(1, 0.5), touchNum=7})
    
    local function refreshCallBack( ... )
        self:tabClick(0,false)
    end
    acNzcxVoApi:requestInit(refreshCallBack)

    -- 防止点穿
    G_addScale9Sp(bkg, ccp(G_getW(bkg)/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bkg), G_getH(bkg)+160), {anchorCcp=ccp(0.5, 0), opacity=0, layerNum=self.layerNum, touchNum=6})

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
end

function acNzcxDialog:refreshTimeLb()
    if self.leftTimeLb == nil then
        self.leftTimeLb = GetTTFLabel(acNzcxVoApi:getTimeStr(),G_getLS(23,20))
        self.leftTimeLb:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-185)
        self.bgLayer:addChild(self.leftTimeLb, 10)
    end
end

function acNzcxDialog:tabClick(idx,isEffect)
    if(isEffect)then
        PlayEffect(audioCfg.mouseClick)
    end

    self:refreshTimeLb()

    local function realSwitchSubTab()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
        if(idx==0)then
            if(self.acTab1==nil)then
                self.acTab1=acNzcxTab1:new()
                self.layerTab1=self.acTab1:init(self.layerNum)
                self.bgLayer:addChild(self.layerTab1)
            end
            if self.layerTab1 then
                self.acTab1:updateUI()
                self.layerTab1:setPosition(ccp(0,0))
                self.layerTab1:setVisible(true)
            end
            if self.layerTab2 then
                self.layerTab2:setPosition(ccp(999333,0))
                self.layerTab2:setVisible(false)
            end
        elseif(idx==1)then
            if(self.acTab2==nil)then
                self.acTab2=acNzcxTab2:new()
                self.layerTab2=self.acTab2:init(self.layerNum)
                self.bgLayer:addChild(self.layerTab2)
            end
            if self.layerTab1 then
                self.layerTab1:setPosition(ccp(999333,0))
                self.layerTab1:setVisible(false)
            end
            if self.layerTab2 then
                self.acTab2:updateUI()
                self.layerTab2:setPosition(ccp(0,0))
                self.layerTab2:setVisible(true)
            end
        end
    end
    
    realSwitchSubTab()
end

function acNzcxDialog:update()
    if self.acTab1 and self.acTab1.updateUI then
        self.acTab1:updateUI()
    end
    if self.acTab2 and self.acTab2.updateUI then
        self.acTab2:updateUI()
    end
end

function acNzcxDialog:tick()
    if self and self:checkCanRefresh() then
        local vo=acNzcxVoApi:getAcVo()
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self then
                self:close()
                do return end
            end
        else
            if self.acTab1 and self.acTab1.tick then
                self.acTab1:tick()
            end
            if self.acTab2 and self.acTab2.tick then
                self.acTab2:tick()
            end
        end

        self:refreshTimeLb()

        if acNzcxVoApi:canReward() == true then
            self:setIconTipVisibleByIdx(true, 1)
        else
            self:setIconTipVisibleByIdx(false, 1)
        end
    end
end
function acNzcxDialog:dispose()
    if self.callBack then
        self.callBack()
    end
    if self.acTab1 and self.acTab1.dispose then
        self.acTab1:dispose()
    end
    if self.acTab2 and self.acTab2.dispose then
        self.acTab2:dispose()
    end

    G_rj("public/acNzcx/acNzcx_bkg.jpg")
    G_rp("public/acNzcx/acNzcxImage")
end
