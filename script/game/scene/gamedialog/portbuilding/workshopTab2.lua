workshopTab2={

}

function workshopTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.expandHeight=G_SH-140
    nc.normalHeight=130
    nc.workShopTab=nil
    nc.extendSpTag=113
    nc.expandIdx={}
    return nc
end

function workshopTab2:init(layerNum, bid, tabClkFun)
    self.bgLayer=CCLayer:create()
    self.tabClkFun=tabClkFun
    self.bid=bid
    self.layerNum=layerNum

    self.workShopTab=workShopApi:getWorkShopResources()

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-160),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv,2)

    return self.bgLayer
end

function workshopTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.workShopTab)
    elseif fn=="tableCellSizeForIndex" then
        if self.expandIdx["k"..idx]~=nil then
            tmpSize=CCSizeMake(G_SW-20,self.expandHeight)
        else
            tmpSize=CCSizeMake(G_SW-20,self.normalHeight)
        end
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:loadCCTableViewCell(cell,idx)
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

--点击了cell或cell上某个按钮
function workshopTab2:cellClick(idx)
    if self.selectedTabIndex==2 then
        return
    end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

--创建或刷新CCTableViewCell
function workshopTab2:loadCCTableViewCell(cell,idx)
   local expanded=false
   if self.expandIdx["k"..idx]==nil then
         expanded=false
   else
         expanded=true
   end
   if expanded then
        cell:setContentSize(CCSizeMake(G_SW-20, self.expandHeight))
   else
        cell:setContentSize(CCSizeMake(G_SW-20, self.normalHeight))
   end
   local rect = CCRect(0, 0, 50, 50);
   local capInSet = CCRect(20, 20, 10, 10);
   local function cellClick(hd,fn,idx)
         return self:cellClick(idx)
   end
   local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
   headerSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.normalHeight-4))
   headerSprie:ignoreAnchorPointForPosition(false);
   headerSprie:setAnchorPoint(ccp(0,0));
   headerSprie:setTag(1000+idx)
   headerSprie:setIsSallow(false)
   headerSprie:setTouchPriority(-42)
   headerSprie:setPosition(ccp(10,cell:getContentSize().height-headerSprie:getContentSize().height));
   cell:addChild(headerSprie)
   
   
   local m_index = tonumber(self.workShopTab[idx+1].sid)
   local lbName=GetTTFLabel(getlocal(self.workShopTab[idx+1].name),G_t4)
   -- lbName:setColor(G_ColorGreen)
   lbName:setPosition(120,headerSprie:getContentSize().height/2+30)
   lbName:setAnchorPoint(ccp(0,0.5));
   headerSprie:addChild(lbName,2)
   
   local lbNum=GetTTFLabel(getlocal("propHave")..bagVoApi:getItemNumId(m_index),G_t6)
   lbNum:setPosition(120,headerSprie:getContentSize().height/2)
   lbNum:setAnchorPoint(ccp(0,0.5));
   headerSprie:addChild(lbNum,2)
   
   local timeSp = CCSprite:createWithSpriteFrameName("IconTime.png");
   timeSp:setAnchorPoint(ccp(0,0.5));
   timeSp:setPosition(110,headerSprie:getContentSize().height/2-30)
   headerSprie:addChild(timeSp,2)
   
  local baseTimeValue = tonumber(self.workShopTab[idx+1].timeConsume)
  if m_index == 3417 then--"车间升级"技能只会减少“48小时生产加速”道具的生成时间
    local skillValue = skillVoApi:getSkillAddPerById("s301")
    if skillValue > 0 then
        baseTimeValue = baseTimeValue - skillValue
    end
  end
   --区域战buff
  local buffValue=0
  if localWarVoApi then
      local buffType=8
      local buffTab=localWarVoApi:getSelfOffice()
      if G_getHasValue(buffTab,buffType)==true then
          buffValue=G_getLocalWarBuffValue(buffType)
      end
  end
  local proTime=math.ceil(baseTimeValue/(1+buffValue))
   local lbTime=GetTTFLabel(GetTimeStr(proTime),G_t11)
   lbTime:setPosition(160,headerSprie:getContentSize().height/2-30)
   lbTime:setAnchorPoint(ccp(0,0.5));
   headerSprie:addChild(lbTime,2)

   local spritebg = CCSprite:createWithSpriteFrameName(self.workShopTab[idx+1].iconbg);
   spritebg:setAnchorPoint(ccp(0,0.5));
   spritebg:setPosition(20,headerSprie:getContentSize().height/2)
   spritebg:setScale(0.7)
   headerSprie:addChild(spritebg,1)

   local sprite = CCSprite:createWithSpriteFrameName(self.workShopTab[idx+1].icon);
   sprite:setAnchorPoint(ccp(0,0.5));
   sprite:setPosition(20,headerSprie:getContentSize().height/2)
   sprite:setScale(0.7)
   headerSprie:addChild(sprite,2)
          
           
   --显示加减号
   local btn
   if expanded==false then
       btn=CCSprite:createWithSpriteFrameName("newUI_moreBtn.png")
   else
       btn=CCSprite:createWithSpriteFrameName("newUI_lessBtn.png")
   end
   btn:setAnchorPoint(ccp(0,0))
   btn:setPosition(ccp(headerSprie:getContentSize().width-10-btn:getContentSize().width,5))
   headerSprie:addChild(btn)
   btn:setTag(self.extendSpTag)

   
   if expanded==true then --显示展开信息
      local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function touchHander()
  
        end
        local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",capInSet,touchHander)
        exBg:setAnchorPoint(ccp(0,0))
        exBg:setContentSize(CCSize(600,self.expandHeight-self.normalHeight-340))
        exBg:setPosition(ccp(20,220))
        exBg:setTag(2)
        cell:addChild(exBg)
        
        local sprite = CCSprite:createWithSpriteFrameName(self.workShopTab[idx+1].icon);
        sprite:setAnchorPoint(ccp(0,0.5));
        sprite:setPosition(0,exBg:getContentSize().height+60)
        exBg:addChild(sprite,2)

        local labelSize = CCSize(400, 100);
        local lbDescription=GetTTFLabelWrap(getlocal(self.workShopTab[idx+1].description),G_t6,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lbDescription:setPosition(140,exBg:getContentSize().height+60)
        lbDescription:setAnchorPoint(ccp(0,0.5));
        exBg:addChild(lbDescription,2)
        
        
        local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
        bgSp:setAnchorPoint(ccp(0,0.5));
        bgSp:setPosition(0,-40);
        exBg:addChild(bgSp,1);
        
        
        local timeSp = CCSprite:createWithSpriteFrameName("IconTime.png");
        timeSp:setAnchorPoint(ccp(0,0.5));
        timeSp:setPosition(30,-80)
        exBg:addChild(timeSp,2)
        
        self:exbgCellForId(idx,exBg,slider)
   end
end

function workshopTab2:exbgCellForId(idx,container)
    
    local typeLb=GetTTFLabel(getlocal("resourceType"),G_t4)
    typeLb:setAnchorPoint(ccp(0.5,0.5))
    typeLb:setPosition(ccp(150,container:getContentSize().height-40))
    container:addChild(typeLb)
    
    local resourceLb=GetTTFLabel(getlocal("resourceRequire"),G_t4)
    resourceLb:setAnchorPoint(ccp(0.5,0.5))
    resourceLb:setPosition(ccp(300,container:getContentSize().height-40))
    container:addChild(resourceLb)
  
    local haveLb=GetTTFLabel(getlocal("resourceOwned"),G_t4)
    haveLb:setAnchorPoint(ccp(0.5,0.5))
    haveLb:setPosition(ccp(450,container:getContentSize().height-40))
    container:addChild(haveLb)
    
    local goldLb=GetTTFLabel(getlocal("money"),G_t6)
    goldLb:setAnchorPoint(ccp(0.5,0.5))
    goldLb:setPosition(ccp(150,container:getContentSize().height-100))
    container:addChild(goldLb)
    
    local goldSp=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
    goldSp:setAnchorPoint(ccp(0.5,0.5))
    goldSp:setPosition(ccp(40,container:getContentSize().height-100))
    goldSp:setScale(0.5)
    container:addChild(goldSp)
    
    local hLb=GetTTFLabel(getlocal("sample_prop_name_2021"),G_t6)
    hLb:setAnchorPoint(ccp(0.5,0.5))
    hLb:setPosition(ccp(150,container:getContentSize().height-170))
    container:addChild(hLb)
    
    local hSp=CCSprite:createWithSpriteFrameName("item_xunzhang_new_1.png")
    hSp:setAnchorPoint(ccp(0.5,0.5))
    hSp:setPosition(ccp(40,container:getContentSize().height-170))
    hSp:setScale(0.7)
    container:addChild(hSp)
    
    local needGoldLb=GetTTFLabel(FormatNumber(self.workShopTab[idx+1].moneyConsume),G_t6)
    needGoldLb:setAnchorPoint(ccp(0.5,0.5))
    needGoldLb:setPosition(ccp(300,container:getContentSize().height-100))
    container:addChild(needGoldLb)

    local haveGoldLb=GetTTFLabel(FormatNumber(playerVoApi:getGold()),G_t6)
    haveGoldLb:setAnchorPoint(ccp(0.5,0.5))
    haveGoldLb:setPosition(ccp(450,container:getContentSize().height-100))
    container:addChild(haveGoldLb)

    local needHLb=GetTTFLabel(FormatNumber(self.workShopTab[idx+1].propConsume[2]),G_t6)
    needHLb:setAnchorPoint(ccp(0.5,0.5))
    needHLb:setPosition(ccp(300,container:getContentSize().height-170))
    container:addChild(needHLb)

    local haveHLb=GetTTFLabel(FormatNumber(bagVoApi:getItemNumId(19)),G_t6)
    haveHLb:setAnchorPoint(ccp(0.5,0.5))
    haveHLb:setPosition(ccp(450,container:getContentSize().height-170))
    container:addChild(haveHLb)
    
    
    
    local m_numLb=GetTTFLabel(" ",G_t11)
    m_numLb:setPosition(68,-40);
    container:addChild(m_numLb,2);
    
    --区域战buff
    local buffValue=0
    if localWarVoApi then
        local buffType=8
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            buffValue=G_getLocalWarBuffValue(buffType)
        end
    end

    local baseTimeValue = tonumber(self.workShopTab[idx+1].timeConsume)
    if tonumber(self.workShopTab[idx+1].sid) == 3417 then--"车间升级"技能只会减少“48小时生产加速”道具的生成时间
      local skillValue = skillVoApi:getSkillAddPerById("s301")
      if skillValue > 0 then
          baseTimeValue = baseTimeValue - skillValue
      end
    end
          
    local proTime=math.ceil(baseTimeValue/(1+buffValue))
    local lbTime=GetTTFLabel(GetTimeStr(proTime),G_t11)
    lbTime:setPosition(70,-80)
    lbTime:setAnchorPoint(ccp(0,0.5));
    container:addChild(lbTime,2)

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        m_numLb:setString(count)
        if count>0 then
         lbTime:setString(GetTimeStr(proTime*count))
         needGoldLb:setString(FormatNumber(self.workShopTab[idx+1].moneyConsume*count))
         needHLb:setString(FormatNumber(self.workShopTab[idx+1].propConsume[2]*count))
         
        end
        
        --object=tolua.cast(object,"LuaCCControlSlider")
        --object:setValue(math.floor(object:getValue()))

    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-42);
    slider:setIsSallow(true);
    
    slider:setMinimumValue(0.0);
    
    slider:setMaximumValue(100.0);
    
    slider:setValue(0);
    slider:setTag(99)
    slider:setPosition(ccp(355,-40))
    container:addChild(slider,2)
    m_numLb:setString(math.floor(slider:getValue()))
    
    


    
     local p1Sp;
      if bagVoApi:getItemNumId(19)>=tonumber(self.workShopTab[idx+1].propConsume[2]) then
         p1Sp=CCSprite:createWithSpriteFrameName("IconCheck.png")
      else
         p1Sp=CCSprite:createWithSpriteFrameName("IconFault.png")
      end
      p1Sp:setAnchorPoint(ccp(0.5,0.5))
      
      p1Sp:setPosition(ccp(400,container:getContentSize().height-170))

    container:addChild(p1Sp)
    
    local p2Sp
      if tonumber(self.workShopTab[idx+1].moneyConsume)<=playerVoApi:getGold() then
         p2Sp=CCSprite:createWithSpriteFrameName("IconCheck.png")
      else
         p2Sp=CCSprite:createWithSpriteFrameName("IconFault.png")
      end
      p2Sp:setAnchorPoint(ccp(0.5,0.5))
      
      p2Sp:setPosition(ccp(400,container:getContentSize().height-100))

    container:addChild(p2Sp)
    
    function touch1()
        -- 0604添加tv拖动判断
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function doProduce()
                --成功添加并调网络接口告诉服务器开始生产
                local function serverUpgrade(fn,data)
                      if base:checkServerData(data)==true then
                        if chapterTaskVoApi then
                            chapterTaskVoApi:addTaskProgressByType("jq26")
                        end
                        self:updateUI()
                        self:tabClkFun()
                      end
                end
                local pid=tonumber(self.workShopTab[idx+1].sid)
                local nums=math.floor(tonumber(slider:getValue()))
                socketHelper:produceProps(pid,nums,serverUpgrade)
                bagVoApi:useItemNumId(19,nums)
            end
            local result,reson = workShopApi:checkUpgradeBeforeSendServer(tonumber(self.workShopTab[idx+1].sid),math.floor(tonumber(slider:getValue())))
            --reson 1:金币不足 2:勋章不足 3:队列不足
            if result==true then
                doProduce()
            else
                if reson ==1 or reson==2 then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+1)
                
                elseif reson==3 then
                    if(G_vipQueueOpen())then
                        vipVoApi:showQueueFullDialog(5,self.layerNum+1,doProduce)
                    else
                        if playerVoApi:getVipLevel()==9 then
                           textStr=getlocal("producedequeisfull2")
                        else
                           textStr=getlocal("producedequeisfull")
                        end
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),textStr,nil,self.layerNum+1)
                    end
                end
            
            end     
        end  
    end
    
    local btnTextSize=28
    if G_getCurChoseLanguage() == "ru" then
        btnTextSize= 22
    end
    local menuItem1 = GetButtonItem("newUI_btn.png","newUI_btn_down.png","newUI_btn_down.png",touch1,11,getlocal("startProduce"),btnTextSize)
    local menu1 = CCMenu:createWithItem(menuItem1);
    menu1:setPosition(ccp(460,-110));
    menu1:setTouchPriority(-42);
    container:addChild(menu1,3);
    
    if bagVoApi:getItemNumId(19)>=tonumber(self.workShopTab[idx+1].propConsume[2]) and tonumber(self.workShopTab[idx+1].moneyConsume)<=playerVoApi:getGold() then
        
        local tnum1=bagVoApi:getItemNumId(19)/tonumber(self.workShopTab[idx+1].propConsume[2])
        local num1 = math.floor(tnum1)
        
        local tnum2=playerVoApi:getGold()/tonumber(self.workShopTab[idx+1].moneyConsume)
        local num2 = math.floor(tnum2)
        if num1<num2 then
            if num1>100 then
                slider:setMaximumValue(100);
                slider:setMinimumValue(1);
            else
                slider:setMinimumValue(1.0);
                slider:setMaximumValue(num1);
                if num1==1 then
                    slider:setMaximumValue(1.0);
                end

            end
            
        else
            if num2>100 then
                slider:setMaximumValue(100);
                slider:setMinimumValue(1);
            else
                slider:setMinimumValue(1.0);
                slider:setMaximumValue(num2);
                if num2==1 then
                    slider:setMaximumValue(1.0);
                end

            end
        end
        
        --[[
        if num1==1 then
            slider:setMinimumValue(1.0);
            slider:setMaximumValue(1.0);
        else
            slider:setMinimumValue(1.0);
        end
   ]]
        slider:setValue(1);
        --slider:setMinimumValue(1.0);
        menuItem1:setEnabled(true)
    else
        slider:setMaximumValue(0);
        --slider:setMinimumValue(0);
        menuItem1:setEnabled(false)
        menu1:setTag(199)
    
    end
    
    local function touchAdd()
        -- 0604添加tv拖动判断
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if slider:getValue()+1<=slider:getMaximumValue() then
                slider:setValue(slider:getValue()+1);
            end
        end
    end
    
    local function touchMinus()
        -- 0604添加tv拖动判断
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if slider:getValue()-1>0 then
                slider:setValue(slider:getValue()-1);
            end
        end
    end
    
    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(549,-40))
    container:addChild(addSp,1)
    addSp:setTouchPriority(-43);
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(ccp(157,-40))
    container:addChild(minusSp,1)
    minusSp:setTouchPriority(-43);
end

function workshopTab2:updateUI()
    self.tv:reloadData()
end

function workshopTab2:tick()
end

function workshopTab2:dispose()
    self.workShopTab=nil
    self.expandIdx={}
end
