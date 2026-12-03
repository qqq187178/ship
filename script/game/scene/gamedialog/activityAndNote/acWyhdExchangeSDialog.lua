--添砖加瓦兑换小面板
acWyhdExchangeSDialog=smallDialog:new()
function acWyhdExchangeSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acWyhdExchangeSDialog:init(layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    local vo = acWyhdVoApi:getAcVo()
    local size = CCSizeMake(550,500)
    self.isTouch=true
    self.isUseAmi=true

    self.itemCost = costTb
    self.itemCostLb = {}

    if useNum and useNum > 0 then
      self.useNum=useNum
    else
      self.useNum=1
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()


    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local costItem1 = FormatItem(vo.acCfg.changeItem2,nil,true)[1]
    local costItem2 = FormatItem(vo.acCfg.changeItem2,nil,true)[2]
    if buyItem and costTb then
        if maxNum and maxNum > 0 then
          self.maxNum=maxNum
        end
        local spY = size.height-110
        local sprite=G_getItemIcon(buyItem,100)
        if sprite then
            sprite:setAnchorPoint(ccp(0,0.5))
            sprite:setPosition(25,spY)
            dialogBg:addChild(sprite,2)
        end

        local nameLb=GetTTFLabelWrap(buyItem.name,G_t4,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0,0))
        nameLb:setPosition(ccp(140,spY+25))
        dialogBg:addChild(nameLb,1)
        if nameLb:getPositionY() +  nameLb:getContentSize().height > self.bgSize.height - 50 then
          nameLb:setPositionY(self.bgSize.height - 50 - nameLb:getContentSize().height)
        end
        
        local descLb=GetTTFLabelWrap(getlocal(buyItem.desc),G_t6,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(140,math.min(spY,nameLb:getPositionY() - 5)))
        dialogBg:addChild(descLb,1)

        local itemNum = GetTTFLabelWrap(getlocal("ac_tzjw_can_exchange",{self.maxNum}),G_t5,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        itemNum:setAnchorPoint(ccp(0.5,1))
        itemNum:setPosition(75, spY - 60)
        dialogBg:addChild(itemNum)
        local startX,startY = size.width * 0.5 - SizeOfTable(costTb) * 100 * 0.5 - 50,120
        for k,v in pairs(costTb) do
          startX = startX + 100
          local cost = self.useNum * v
          local costLb=GetTTFLabel(FormatNumber(cost),25)
          costLb:setAnchorPoint(ccp(0.5,0.5))
          costLb:setPosition(ccp(startX,startY))
          dialogBg:addChild(costLb)
          self.itemCostLb[k] = costLb

          local picStr
          local iconSize = 33
          local isEnought = false
          local id=tonumber(string.sub(k,2))
          local pNumTb = {bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id),bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id)}
          if pNumTb[id] and pNumTb[id] >= cost then
            isEnought = true
          end
          -- picStr = "ac_tzjw_p"..id..".png"
          if id==1 then
            picStr = costItem1.pic
          else
            picStr = costItem2.pic
          end
          if isEnought == false then
            costLb:setColor(G_ColorRed)
          else
            costLb:setColor(G_ColorWhite)
          end
          
          if picStr then
            local costIcon=CCSprite:createWithSpriteFrameName(picStr)
            costIcon:setAnchorPoint(ccp(1,0.5))
            costIcon:setPosition(ccp(-2,costLb:getContentSize().height/2))
            costLb:addChild(costIcon)
            costIcon:setScale(iconSize/costIcon:getContentSize().width)
          end
        end

        local height=startY + 85
        local areaBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        areaBg:setPosition(ccp(size.width/2,height))
        areaBg:setOpacity(180)
        areaBg:setContentSize(CCSize(size.width-4,120))
        dialogBg:addChild(areaBg)

        local function sliderTouch(handler,object)
            if newGuidMgr:isNewGuiding() == true then
                do
                  return
                end
            end
            
            local count = math.floor(object:getValue())
            self.useNum=count                
            if self.numLb then
              self.numLb:setString(self.useNum)
            end

            for k,v in pairs(self.itemCost) do
              local costLb = self.itemCostLb[k]
              if costLb then
                  local cost = self.useNum * v
                  costLb:setString(FormatNumber(cost))
                  local isEnought = false
                  local id=tonumber(string.sub(k,2))
                  local pNumTb = {bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id),bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id)}
                  if pNumTb[id] and pNumTb[id] >= cost then
                    isEnought = true
                  end
                  if isEnought == false then
                    costLb:setColor(G_ColorRed)
                  else
                    costLb:setColor(G_ColorWhite)
                  end
              end
            end
        end
        local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
        local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
        local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
        slider:setScale(0.8)
        slider:setTouchPriority(-(layerNum-1)*20-3)
        slider:setIsSallow(true)
        
        slider:setMinimumValue(1)
        
        slider:setMaximumValue(self.maxNum)
        
        slider:setValue(self.useNum)
        slider:setPosition(ccp(size.width/2+70,height))
        dialogBg:addChild(slider)


        local function resetSliderValue(valueNum)
          if valueNum and valueNum >= 0 then
            slider:setValue(valueNum)
          end
        end

        local function touchNumBg(object,name,tag)
            if self.maxNum then
              local numLen = string.len(self.maxNum)
              smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,layerNum+1,numLen,resetSliderValue,getlocal("youhua_buyNum"),getlocal("youhua_setPropNum"))
            end
        end

        local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
        numBg:setAnchorPoint(ccp(0.5,0.5))
        numBg:setTouchPriority(-(layerNum-1)*20-4)
        numBg:setPosition(80,height)
        dialogBg:addChild(numBg)
        
        self.numLb=GetTTFLabel(math.floor(slider:getValue()),G_t5)
        self.numLb:setAnchorPoint(ccp(0.5,0.5))
        self.numLb:setPosition(ccp(80,height))
        dialogBg:addChild(self.numLb)
        
        local function touchAdd()
            if newGuidMgr:isNewGuiding() then --新手引导
                    do
                      return
                    end
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            slider:setValue(slider:getValue()+1);
        end
        
        local function touchMinus()
            if newGuidMgr:isNewGuiding() then --新手引导
                    do
                      return
                    end
            end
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
        
        local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
        addSp:setPosition(ccp(size.width-35,height))
        dialogBg:addChild(addSp)
        addSp:setTouchPriority(-(layerNum-1)*20-3)
        
        local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
        minusSp:setPosition(ccp(180,height))
        dialogBg:addChild(minusSp)
        minusSp:setTouchPriority(-(layerNum-1)*20-3)

    
        local function buyHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if callback then
                callback(self.useNum)
            end
            self:close()
        end
        local buyBtnSize=25
        if G_getCurChoseLanguage()=="ru" then
            buyBtnSize=22
        end
        btnStr=btnStr or getlocal("buy")
        local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler,2,btnStr,buyBtnSize)
        local buyMenu=CCMenu:createWithItem(buyItem)
        buyMenu:setPosition(ccp(size.width/2,60))
        buyMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(buyMenu,1)
    end

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acWyhdExchangeSDialog:dispose()
    self = nil
end