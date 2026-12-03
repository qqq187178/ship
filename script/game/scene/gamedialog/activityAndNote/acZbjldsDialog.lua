acZbjldsDialog=commonDialog:new()

function acZbjldsDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    G_ap("public/aczjdz_new")
    G_ap("public/acLzjs/acLzjsImages")
    G_ap("public/newYearImages_2021/newYearImages2_2021",1)
    return nc
end

function acZbjldsDialog:resetTab()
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

function acZbjldsDialog:initTableView()
    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg = CCSprite:create("public/acZbjlds/acZbjlds_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(bkg)

    local cfg = acZbjldsVoApi:getCfg()

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_zbjlds_tab1_info4"),"\n",getlocal("ac_zbjlds_tab1_info3",{cfg.time}),"\n",getlocal("ac_zbjlds_tab1_info2"),"\n",getlocal("ac_zbjlds_tab1_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setPosition(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 175)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(0,0)
    self.bgLayer:addChild(menuDesc,10)

    self:refreshScheduler()

    self:tabClick(0,false)
end

function acZbjldsDialog:refreshScheduler()
    if self.scheduleProgramTimer == nil then
        self.scheduleProgramTimer = AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-343),11,22,"","ac_pjjl_barBg.png","ac_pjjl_bar.png",33)
        self.scheduleProgramTimer:setPercentage(((acZbjldsVoApi:getUpTotalNum()-acZbjldsVoApi:getUpLeftNum())/acZbjldsVoApi:getUpTotalNum())*100)

        local flagSp1 = CCSprite:createWithSpriteFrameName("ac_pjjl_scheduleIcon.png")
        flagSp1:setPosition(-flagSp1:getContentSize().width/2,self.scheduleProgramTimer:getContentSize().height/2)
        self.scheduleProgramTimer:addChild(flagSp1)

        G_addSp(flagSp1, ccp(flagSp1:getContentSize().width/2,-5), "ac_nqct_num_0.png", {anchorCcp=ccp(0.5,1),childNum=2})

        local flagSp2 = CCSprite:createWithSpriteFrameName("ac_pjjl_scheduleIcon.png")
        flagSp2:setPosition(self.scheduleProgramTimer:getContentSize().width+flagSp2:getContentSize().width/2,self.scheduleProgramTimer:getContentSize().height/2)
        self.scheduleProgramTimer:addChild(flagSp2)

        local totalNum = tostring(acZbjldsVoApi:getUpTotalNum())
        local len = #totalNum
        local posXTb = G_getIconSequencePosx(2,26,flagSp2:getContentSize().width/2,len)
        for k=1,len,1 do
            G_addSp(flagSp2, ccp(posXTb[k],-5), "ac_nqct_num_"..string.sub(totalNum,k,k)..".png", {anchorCcp=ccp(0.5,1),childNum=2})
        end

        local nameLb=GetTTFLabel(getlocal("ac_zbjlds_schedule"),G_t5)
        nameLb:setAnchorPoint(ccp(0,0))
        nameLb:setPosition(20,self.scheduleProgramTimer:getContentSize().height+5)
        nameLb:setColor(G_PropertyColor23)
        self.scheduleProgramTimer:addChild(nameLb)

        local descLb=GetTTFLabelWrap(getlocal("ac_zbjlds_scheduleDesc",{acZbjldsVoApi:getUpLeftNum()}),G_getLS(22,18),CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5,1))
        descLb:setPosition(self.scheduleProgramTimer:getContentSize().width/2,-20)
        descLb:setColor(G_PropertyColor23)
        self.scheduleProgramTimer:addChild(descLb)
    else
        self.scheduleProgramTimer:setPercentage(((acZbjldsVoApi:getUpTotalNum()-acZbjldsVoApi:getUpLeftNum())/acZbjldsVoApi:getUpTotalNum())*100)
    end
end

function acZbjldsDialog:refreshTimeLb()
    local st, et
    if self.selectedTabIndex == 0 then
        st, et = acZbjldsVoApi:getActiveTime()
    else
        st, et = acZbjldsVoApi:getRewardTime()
    end
    local str = activityVoApi:getActivityTimeStr(st, et)
    if self.leftTimeLb == nil then
        self.leftTimeLb = GetTTFLabel(str,G_getLS(23,20))
        self.leftTimeLb:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-175)
        self.bgLayer:addChild(self.leftTimeLb, 10)
    else
        self.leftTimeLb:setString(str)
    end
end

function acZbjldsDialog:tabClick(idx,isEffect)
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
              self.acTab1=acZbjldsTab1:new()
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
                self.acTab2=acZbjldsTab2:new()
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
    
    if idx==0 then
        realSwitchSubTab()
    else
        -- if(self.acTab2==nil)then
        --     local function requestCallBack()
        --         if self:checkCanRefresh() then
        --             realSwitchSubTab()
        --         end
        --     end
        --     acZbjldsVoApi:ranklist(requestCallBack)
        -- else
            realSwitchSubTab()
        -- end
    end
end

function acZbjldsDialog:update()
    if self.acTab1 and self.acTab1.updateUI then
        self.acTab1:updateUI()
    end
    if self.acTab2 and self.acTab2.updateUI then
        self.acTab2:updateUI()
    end
end

function acZbjldsDialog:tick()
    if self and self:checkCanRefresh() then
        local vo=acZbjldsVoApi:getAcVo()
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self then
                -- self:close()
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

        local showFlag, numFlag = acZbjldsVoApi:canReward()
        if showFlag then
            if numFlag == 3 then
                self:setNewIconTipVisibleByIdx(true, 1)
                self:setNewIconTipVisibleByIdx(true, 2)
            else
                if numFlag == 1 then
                    self:setNewIconTipVisibleByIdx(true, 1)
                    self:setNewIconTipVisibleByIdx(false, 2)
                elseif numFlag == 2 then
                    self:setNewIconTipVisibleByIdx(false, 1)
                    self:setNewIconTipVisibleByIdx(true, 2)
                end
            end
        else
            self:setNewIconTipVisibleByIdx(false, 1)
            self:setNewIconTipVisibleByIdx(false, 2)
        end
    end
end
function acZbjldsDialog:dispose()
    if self.acTab1 and self.acTab1.dispose then
        self.acTab1:dispose()
    end
    if self.acTab2 and self.acTab2.dispose then
        self.acTab2:dispose()
    end

    G_rj("public/acZbjlds/acZbjlds_bkg.jpg")
    G_rp("public/aczjdz_new")
    G_rp("public/acLzjs/acLzjsImages")
    G_rp("public/newYearImages_2021/newYearImages2_2021",1)
end