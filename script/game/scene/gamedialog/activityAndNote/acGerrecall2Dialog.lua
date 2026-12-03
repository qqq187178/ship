acGerrecall2Dialog=commonDialog:new()

function acGerrecall2Dialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        gcTab1=nil,
        gcTab2=nil,
        gcTab3=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acGerrecall2Dialog:showDialog(layerNum,callFun)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.gerrecall then
            acGerrecallVoApi:updata(sData.data.gerrecall)

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acGerrecall.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDouble11.plist")

            G_ap("public/allianceDomain/allianceDomainMiniMap")

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            local tabTb = {getlocal("ac_movgazh2_tab1"),getlocal("ac_movgazh2_tab2"),getlocal("ac_movgazh2_tab3")}
            local openDialog=acGerrecall2Dialog:new()
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,"",true,layerNum);
            sceneGame:addChild(vd,layerNum)
            if callFun then
                callFun(openDialog)
            end
        end
    end

    socketHelper:gerrecall_refresh(realSwitchSubTab)
end

function acGerrecall2Dialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acGerrecall2Dialog:initTableView()

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    self.bkgW=580
    self.bkgH=820
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_dialog_bkg.png",CCRect(20, 473, 1, 1),function()end)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)

    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_movgazh2_title"),G_mainTitleSize)
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-10))
    self.bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acGerrecall_close.png","acGerrecall_closeDown.png","acGerrecall_closeDown.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW-5,self.bkgH-2)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local logoSp = CCSprite:createWithSpriteFrameName("acGerrecall_logo.png")
    logoSp:setAnchorPoint(ccp(0,1))
    logoSp:setPosition(ccp(5, self.bkgH-120))
    bkg:addChild(logoSp)

    self:tabClick(0)
    return self.bgLayer
end

function acGerrecall2Dialog:getTabBtnPic(tabNum)
    return "acGerrecall_tab_bkg1.png","acGerrecall_tab_bkg2.png"
end

function acGerrecall2Dialog:resetTab()
    local index=0
    local sx=(G_VisibleSizeWidth-580)*0.5+self.allTabs[1]:getContentSize().width*0.5+1
    local sy=G_VisibleSizeHeight-(G_VisibleSizeHeight-820)*0.5-73
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(sx,sy)
        elseif index==1 then
            tabBtnItem:setPosition(sx+193,sy)
        elseif index==2 then
            tabBtnItem:setPosition(sx+385,sy)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acGerrecall2Dialog:tabClick(idx)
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

function acGerrecall2Dialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acGerrecall2Dialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acGerrecall2Dialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["gcTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acGerrecall2Tab1:new()
	   	elseif(tabType==2)then
	   		tab=acGerrecall2Tab2:new()
	   	else
	   		tab=acGerrecall2Tab3:new()
	   	end
	   	self["gcTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self,self.bkgW,self.bkgH)
	   	self.bkg:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["gcTab"..tabType].updateUI then
                    self["gcTab"..tabType]:updateUI()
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

function acGerrecall2Dialog:update()
    if self.gcTab1 and self.gcTab1.updateUI then
        self.gcTab1:updateUI()
    end
    if self.gcTab2 and self.gcTab2.updateUI then
        self.gcTab2:updateUI()
    end
    if self.gcTab3 and self.gcTab3.updateUI then
        self.gcTab3:updateUI()
    end
end

function acGerrecall2Dialog:tick()
    local vo=acGerrecallVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acGerrecall2Dialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acGerrecall.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acGerrecall.png")

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    if self.gcTab1 and self.gcTab1.dispose then
        self.gcTab1:dispose()
    end
    if self.gcTab2 and self.gcTab2.dispose then
        self.gcTab2:dispose()
    end
    if self.gcTab3 and self.gcTab3.dispose then
        self.gcTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.gcTab1=nil
    self.gcTab2=nil
    self.gcTab3=nil
end
