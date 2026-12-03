acActiveTaskDialog=commonDialog:new()

function acActiveTaskDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acCND21/acCND21")
    G_ap("public/acCND21/acCND21_3")
    G_ap("public/acZzjx2V2/acZzjx2V9_1")
    -- G_ap("public/acLzjs/acLzjsImages")
    G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/acFqdzzV5/acFqdzzV7")
   
    return nc
end

function acActiveTaskDialog:resetTab()
    local vo = acActiveTaskVoApi:getAcVo()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        if vo and (vo.version == 26) then
            sc = 1
            if index == 0 then
                tabBtnItem:setPosition(G_SW/2-150, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 70)
            elseif index == 1 then
                tabBtnItem:setPosition(G_SW/2+150, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 70)
            end
        else
            if index==0 then
                tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
            elseif index==1 then
                tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
            end
        end
        tabBtnItem:setScale(sc)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acActiveTaskDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     elseif (self.selectedTabIndex==2) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
    --     end
    -- end
end

function acActiveTaskDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.activeTask then
            acActiveTaskVoApi:updateData(sData.data.activeTask) 
            self:initTitle()
            self:refreshRedBg()
        end
    end
    socketHelper:activeTask_refresh(realSwitchSubTab)
end

function acActiveTaskDialog:initTitle()
    local vo = acActiveTaskVoApi:getAcVo()

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    local bannerstr = "acCND21_banner.png"
    if vo and vo.acCfg.version == 2 then
        bannerstr = "acCND21_banner_v2.png"
    elseif vo and vo.acCfg.version == 4 then
        bannerstr = "acCND21_banner_v4.png"
    elseif vo and vo.acCfg.version == 5 then
        bannerstr = "acCND21_banner_v5.png"
    elseif vo and vo.acCfg.version == 6 then
        bannerstr = "acCND21_banner_v6.png"
    elseif vo and vo.acCfg.version == 7 then
        bannerstr = "acCND21_banner_v7.png"
    elseif vo and vo.acCfg.version == 8 then
        bannerstr = "acCND21_banner_v8.png"
    elseif vo and vo.acCfg.version >= 9 then
        bannerstr = "acCND21_banner_v"..vo.acCfg.version..".png"
    end
    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), bannerstr, {anchorCcp=ccp(0.5,1),childNum=0})
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-6)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,410))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,1))
    topForbidBg:setPosition(G_SW/2,G_SH)
    self.bgLayer:addChild(topForbidBg,9)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 170), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)

    local infokey = "ac_activeTask_info"
    if vo and vo.acCfg and vo.acCfg.version == 11 then
        infokey = "ac_activeTask_v11_info"
    end
    -- if G_isGermony() == true or (vo and vo.acCfg and vo.acCfg.version == 11) then
    --     infokey = "ac_activeTaskGE_info"
    -- end
    if vo and vo.appear and vo.appear >= 20 then           --两个活动组同时存在且活动重复 特殊处理
        infokey = "ac_activeTask_appear_v" .. vo.appear .. "_info"
    end
    infokey = "ac_activeTask_info"
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 4, infokey,{touchNum=9, scale=1})


    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self:tabClick(0)
end

function acActiveTaskDialog:tabClick(idx,isEffect)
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
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.activeTask then
    --         acActiveTaskVoApi:updata(sData.data.activeTask) 
            callBack()
    --     end
    -- end
    -- socketHelper:activeTask_getRank(realSwitchSubTab)
end

function acActiveTaskDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acActiveTaskDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acActiveTaskDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acActiveTaskTab1:new()
      elseif(tabType==2)then
        tab=acActiveTaskTab2:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    --self["acTab"..tabType]:updateUI()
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

function acActiveTaskDialog:refreshRedBg()
    local show_tab1=acActiveTaskVoApi:checkHasR(1)
    local show_tab2=acActiveTaskVoApi:checkHasR(2)
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acActiveTaskDialog:tick()
    if acActiveTaskVoApi:acIsStop()==true then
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

function acActiveTaskDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acActiveTaskDialog:refreshIconTipVisible()
end

function acActiveTaskDialog:dispose()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    G_rp("public/acCND21/acCND21")
    G_rp("public/acZzjx2V2/acZzjx2V9_1")
    G_rp("public/acCND21/acCND21_3")
    -- G_rp("public/acLzjs/acLzjsImages")
    G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/acFqdzzV5/acFqdzzV7")
end
