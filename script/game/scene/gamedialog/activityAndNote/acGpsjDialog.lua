acGpsjDialog={}

function acGpsjDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acGpsj/acGpsj",1,true)
    G_ap("public/acdybjj",1,true)
    G_ap("public/newYearImages")
    require "luascript/script/game/scene/gamedialog/activityAndNote/acGpsjTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acGpsjTab2"
    return nc
end

function acGpsjDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent

    local tabTb={getlocal("ac_gpsj_tab1"),getlocal("ac_gpsj_tab2")}
    self.allTabs={}
    
    local function callbackG()
        self:initTab(tabTb)
        self:initTableView()
    end
    acGpsjVoApi:requestInitData(callbackG)
    
    return self.bgLayer
end

function acGpsjDialog:showDialog(layerNum)
    local function requestCallback()
        local td = acGpsjDialog:new()
        local tabTb={getlocal("ac_gpsj_tab1"),getlocal("ac_gpsj_tab2")}
        local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_gpsj_title"),true,layerNum + 1)
        sceneGame:addChild(dialog,layerNum)
    end
    acGpsjVoApi:requestInitData(requestCallback)
end

function acGpsjDialog:getTabLbColor(state) --1 未选中 2 选中
    if state == 1 then
        return G_tabTitleColorUnselected
    elseif state == 2 then
        return G_tabTitleColorSelected
    end
end

function acGpsjDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(2))

         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(1))

         end
    end
end

function acGpsjDialog:initTab(tabTb)
    local tabBtn=CCMenu:create()
   local tabIndex=0
   local tabBtnItem;
   if tabTb~=nil then
      local titleSize = 20
       for k,v in pairs(tabTb) do
            local fontSize = 30
            if self.tabDisplayType and self.tabDisplayType=="anniversary2" then
            else
                local picName,picNameDown = G_getTabPicName(1)
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            end
           tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))

           local function tabClick(idx)
               self.oldSelectedTabIndex=self.selectedTabIndex
               self:tabClickColor(idx)
               return self:tabClick(idx)
           end
           tabBtnItem:registerScriptTapHandler(tabClick)

           local lb=GetTTFLabelWrap(v,G_getLS(titleSize,18),CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
           lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
           tabBtnItem:addChild(lb,1)
           lb:setTag(31)
           if k~=1 then
              lb:setColor(self:getTabLbColor(1))
            else
              lb:setColor(self:getTabLbColor(2))
           end
       
        local numHeight=25
        local iconWidth=36
        local iconHeight=36
        local newsNumLabel = GetTTFLabel("0",numHeight)
        newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
        newsNumLabel:setTag(11)
        --newsNumLabel:setColor(G_ColorRed) 
          local capInSet1 = CCRect(17, 17, 1, 1)
          local function touchClick()
          end
          local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
        if newsNumLabel:getContentSize().width+10>iconWidth then
            iconWidth=newsNumLabel:getContentSize().width+10
        end
          newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
        newsIcon:ignoreAnchorPointForPosition(false)
        --newsIcon:setAnchorPoint(CCPointMake(0,0.5))
          --newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width-40,tabBtnItem:getContentSize().height-25))
        newsIcon:setAnchorPoint(CCPointMake(1,0.5))
          newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15))
          newsIcon:addChild(newsNumLabel,1)
          newsNumLabel:setColor(G_ColorWhite)
      newsIcon:setTag(10)
        newsIcon:setVisible(false)
        tabBtnItem:addChild(newsIcon)
       
           local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png");
           tipSp:setAnchorPoint(CCPointMake(1,0.5))
           tipSp:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15));
           tipSp:setTag(101);
           tipSp:setVisible(false)
            tabBtnItem:addChild(tipSp)

            local newtipSp = CCSprite:createWithSpriteFrameName("newNumBg.png");
            newtipSp:setAnchorPoint(CCPointMake(1,0.5))
            newtipSp:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15));
            newtipSp:setTag(996996);
            newtipSp:setVisible(false)
            tabBtnItem:addChild(newtipSp)
      
           local lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
            lockSp:setAnchorPoint(CCPointMake(0,0.5))
            lockSp:setPosition(ccp(10,tabBtnItem:getContentSize().height/2))
            lockSp:setScaleX(0.7)
            lockSp:setScaleY(0.7)
            tabBtnItem:addChild(lockSp,3)
            lockSp:setTag(30)
            lockSp:setVisible(false)
      
           self.allTabs[k]=tabBtnItem
           tabBtn:addChild(tabBtnItem)
           -- tabBtn:setTouchPriority(-(layerNum-1)*20-4)
           tabBtnItem:setTag(tabIndex)
           tabIndex=tabIndex+1
       end
   end
   tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,5)

    self:resetTab()
end

function acGpsjDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem=v
        local sc=1.05
        tabBtnItem:setScale(sc)
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,G_getH(self.bgLayer)-tabBtnItem:getContentSize().height/2)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,G_getH(self.bgLayer)-tabBtnItem:getContentSize().height/2)
        end

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acGpsjDialog:resetForbidLayer()

end

function acGpsjDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    self:tabClick(0)
end

function acGpsjDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        if idx==0 then
            local hasChooseType = acGpsjVoApi:checkHasChoosed(1) -- 参数对应第几个分类
            if hasChooseType == false then -- 没选奖励类型
                local function callFunc(tag)
                    if self.acTab1 and self.acTab1.updateUI then
                        self.acTab1:updateUI(tag, true)
                    end
                end
                acGpsjVoApi:showSelectDialog(1, self.layerNum + 1, callFunc)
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

function acGpsjDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acGpsjDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acGpsjDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acGpsjTab1:new()
        elseif(tabType==2)then
            tab=acGpsjTab2:new()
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
                        if tabType == 1 then
                            self["acTab"..tabType]:updateUI(nil, true)
                        else
                            self["acTab"..tabType]:updateUI()
                        end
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

function acGpsjDialog:tick()
    if acGpsjVoApi:acIsStop()==true then
        self.parent:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acGpsjDialog:update()
end

function acGpsjDialog:refreshIconTipVisible()
end

function acGpsjDialog:dispose()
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
    G_rp("public/acGpsj/acGpsj",2)
    G_rp("public/acdybjj",2)
    G_rp("public/newYearImages")
end
