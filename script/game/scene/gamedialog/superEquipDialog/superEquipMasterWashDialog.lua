--装备大师面板
superEquipMasterWashDialog=commonDialog:new()

function superEquipMasterWashDialog:new(parentDialog,washType,showIndex)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parentDialog = parentDialog
    self.list=nil
    self.showMasterList = nil--当前展示的装备大师列表
    self.masterLayer = nil
    self.washType = washType--洗练类型
    self.showIndex = showIndex--显示第几个大师
    self.costShowTb = nil--洗练消耗的道具
    
    return nc
end
--设置对话框里的tableView
function superEquipMasterWashDialog:initTableView()
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  self.panelLineBg:setAnchorPoint(ccp(0,0))
  self.panelLineBg:setPosition(ccp(0,0))
  -- self.panelLineBg:setVisible(false)

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local bg=CCSprite:create("public/superEquip/seMaster_bg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  bg:setAnchorPoint(ccp(0.5,1))
  bg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80))
  self.panelLineBg:addChild(bg)


  local function onTouchInfo()
      if G_checkClickEnable()==false then
          do return end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local tipsSize=25
      if G_isLongLanguage()==true then
          tipsSize=20
      end
      -- 提示文字
      local infoTb = {" ",getlocal("superEquip_master_wash_info4"),getlocal("superEquip_master_wash_info3"),getlocal("superEquip_master_wash_info2"),getlocal("superEquip_master_wash_info1")," "}
      local tabColor = {}

      local sd=smallDialog:new()
      local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,infoTb,tipsSize,tabColor)
      sceneGame:addChild(dialogLayer,self.layerNum+1)
      dialogLayer:setPosition(ccp(0,0))
  end

  local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",onTouchInfo,11,nil,nil)
  infoItem:setAnchorPoint(ccp(1,1))
  local infoBtn = CCMenu:createWithItem(infoItem)
  infoBtn:setPosition(ccp(bg:getContentSize().width - 20,bg:getContentSize().height - 50))
  infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  bg:addChild(infoBtn)

end

--用户处理特殊需求,没有可以不写此方法
function superEquipMasterWashDialog:doUserHandler()
    self.list={}
    self.showMasterList = superEquipVoApi:getSEMasterList()
    local len = 0
    if self.showMasterList then
      len = SizeOfTable(self.showMasterList)
    end
    if len > 0 then
      for i=1,len do
          local layer=self:initMasterDetail(i)
          self.list[i]=layer--要放在下面刷新内容的前面
          self:updateMasterAtt(i)
          layer:setAnchorPoint(ccp(0,0))
          layer:setPosition(ccp(0,10))
          self.bgLayer:addChild(layer)
      end
      -- 检测边界
      local function checkBound(toType,isTouch)
          -- 往左(减)
          if toType==1 then
              -- 如果达到最大值，则无法左滑
              if self.showIndex > 1 then
                  return true
              end 
          else -- 往右(加)
              if self.showIndex < len then -- 第一页为最新的，则无法往右
                  return true
              end
          end
          return false
      end
      require "luascript/script/componet/pageDialog"
      self.masterLayer=pageDialog:new()
      local isShowBg=false
      local isShowPageBtn=true

      local function updateBtnByPage(selectPage)
        if self.masterLayer then
            if len <= 1 then
                self.masterLayer:setBtnEnabled(1,false)
                self.masterLayer:setBtnEnabled(2,false)
            elseif selectPage>=len then
                self.masterLayer:setBtnEnabled(2,false)
                self.masterLayer:setBtnEnabled(1,true)
            elseif selectPage<=1 then
                self.masterLayer:setBtnEnabled(1,false)
                self.masterLayer:setBtnEnabled(2,true)
            else
                self.masterLayer:setBtnEnabled(1,true)
                self.masterLayer:setBtnEnabled(2,true)
            end
        end
      end
      local function onPage(topage)
        self.showIndex = topage
        self:updateMasterDetail(topage)
        updateBtnByPage(topage)
      end
      local posY=G_VisibleSizeHeight - 220
      local leftBtnPos=ccp(40,posY)
      local rightBtnPos=ccp(G_VisibleSizeWidth-40,posY)
      self.masterLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,self.showIndex,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,checkBound,nil,nil,"acc_left_btn.png")
      updateBtnByPage(self.showIndex)
    end

    local grayBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    grayBgSp:setAnchorPoint(ccp(0.5,1))
    grayBgSp:setTouchPriority(-(self.layerNum-1)*20-10)
    grayBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,40))
    grayBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(grayBgSp)

    local cfg = superEquipVoApi:getMasterWashCfg()
    local iconStartX = 60
    self.costShowTb = {}
    if cfg then
      for i=1,SizeOfTable(cfg) do
        local costReward = superEquipVoApi:getMasterWashCost(i)
        if costReward then
            local costIcon = CCSprite:createWithSpriteFrameName(costReward.pic)
            costIcon:setAnchorPoint(ccp(1,0.5))
            grayBgSp:addChild(costIcon)
            costIcon:setPosition(ccp(iconStartX, 20))
            
            local hadNum = 0
            if costReward.key=="gems" then
                hadNum = playerVoApi:getGems()
            else
                hadNum = bagVoApi:getItemNumId(costReward.id)
            end

            local costLb = GetTTFLabel(FormatNumber(hadNum),G_t5)
            costLb:setAnchorPoint(ccp(0,0.5))
            grayBgSp:addChild(costLb)
            costLb:setPosition(costIcon:getPosition())

            if hadNum < costReward.num then
              costLb:setColor(G_ColorRed)
            end
            
            table.insert(self.costShowTb,{costLb,costReward})
            iconStartX = iconStartX + 120
        end
      end
    end
end

function superEquipMasterWashDialog:initMasterDetail(masterIndex)
    local contentLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    local contentWidth = G_VisibleSizeWidth
    local contentHeight = G_VisibleSizeHeight-125
    contentLayer:setContentSize(CCSizeMake(contentWidth,contentHeight))

    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    if masterVo then
      local masterPic = masterVo:getIconPic()
      local masterName = masterVo:getName()
      local masterStrong = masterVo:getWashStrong()--强度
      local masterMaxStrong = masterVo:getMaxWashStrong()--最大强度
      local isBattle = masterVo:checkIfBattled()
      if isBattle == true then
        masterName= masterName.."("..getlocal("superEquip_battle")..")"
      end

      local mIcon=CCSprite:createWithSpriteFrameName(masterPic)
      mIcon:setAnchorPoint(ccp(0.5,1))
      mIcon:setPosition(ccp(contentWidth/2,contentHeight))
      contentLayer:addChild(mIcon,1)
      mIcon:setTag(6)

      local nameBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
      nameBg:setAnchorPoint(ccp(0.5,1))
      nameBg:setPosition(ccp(contentWidth/2,contentHeight - mIcon:getContentSize().height))
      contentLayer:addChild(nameBg,2)

      local nameLb=GetTTFLabelWrap(masterName,G_t10,CCSizeMake(contentWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
      nameLb:setAnchorPoint(ccp(0.5,1))
      nameLb:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height - 5))
      nameBg:addChild(nameLb)
      if isBattle == true then
        nameLb:setColor(G_ColorRed)
      end

      local strongLb=GetTTFLabel(getlocal("superEquip_master_washStrong",{masterStrong}),G_t5)
      strongLb:setAnchorPoint(ccp(0.5,1))
      strongLb:setPosition(ccp(contentWidth/2,nameBg:getPositionY() - nameBg:getContentSize().height + 5))
      contentLayer:addChild(strongLb,3)
      strongLb:setTag(10)

      local masterStrongNotSaved = masterVo:getWashStrongNotSaved()
      local strongNotSavedLb=GetTTFLabel("",20)
      strongNotSavedLb:setAnchorPoint(ccp(0,1))
      strongNotSavedLb:setPosition(ccp(strongLb:getPositionX() + strongLb:getContentSize().width/2 + 20,strongLb:getPositionY()))
      contentLayer:addChild(strongNotSavedLb,3)
      strongNotSavedLb:setTag(11)
      if masterStrongNotSaved == 0 then
        strongNotSavedLb:stopAllActions()
        strongNotSavedLb:setVisible(false)
      else
        masterStrongNotSaved = masterStrongNotSaved - masterStrong
        if masterStrongNotSaved > 0 then
          strongNotSavedLb:setString("+"..tostring(masterStrongNotSaved))
          strongNotSavedLb:setColor(G_ownedColor)
        else
          strongNotSavedLb:setString(tostring(masterStrongNotSaved))
          strongNotSavedLb:setColor(G_ColorRed)
        end 
        local fadeIn = CCFadeTo:create(1.5,255)
        local fadeOut = CCFadeTo:create(1.5,80)
        local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
        strongNotSavedLb:runAction(CCRepeatForever:create(seq))        
      end

      local addTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
      addTitleBg:setAnchorPoint(ccp(0.5,1))
      addTitleBg:setPosition(ccp(contentWidth/2,contentHeight/2 + 40))
      contentLayer:addChild(addTitleBg,7)

      local addTitlelb = GetTTFLabelWrap(getlocal("superEquip_master_add"),G_t10,CCSizeMake(contentWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
      addTitlelb:setAnchorPoint(ccp(0.5,1))
      addTitlelb:setPosition(ccp(addTitleBg:getContentSize().width/2,addTitleBg:getContentSize().height - 5))--标题占用30像素
      addTitleBg:addChild(addTitlelb)


      local btnY,costY,checkY = 40,95,155
      if G_isIphoneX() == true or G_isIphone5()==true then
        btnY = 80
        costY = 160
        checkY = 240
      end
      if G_isIPad(1,2) == 1 then
        btnY = 20
      end
      
      require("luascript/script/game/gamemodel/activity/acZbjldsVoApi")
      if acZbjldsVoApi:isOpen() == true then
        costY = costY + 5
      end

      local function gotoWashAuto()
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          self:gotoWashAuto(masterIndex)
      end
      local washAutoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoWashAuto,nil,getlocal("superEquip_master_washAuto"),25)
      local washAutoMenu = CCMenu:createWithItem(washAutoItem)
      washAutoMenu:setPosition(ccp(contentWidth/2 - 200,btnY))
      washAutoMenu:setTouchPriority(-(self.layerNum-1)*20-3)
      contentLayer:addChild(washAutoMenu)

      local function gotoWash()
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          self:gotoWash(masterIndex,self.washType)
      end
      local washItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoWash,nil,getlocal("superEquip_master_wash"),25)
      local washMenu = CCMenu:createWithItem(washItem)
      washMenu:setPosition(ccp(contentWidth/2,btnY))
      washMenu:setTouchPriority(-(self.layerNum-1)*20-3)
      contentLayer:addChild(washMenu)

      local function gotoSave()
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          self:gotoSaveWashData(masterIndex)
      end
      local saveItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoSave,113,getlocal("collect_border_save"),25)
      if masterVo and masterVo.lastWashTb and SizeOfTable(masterVo.lastWashTb) == 0 then
        saveItem:setEnabled(false)
      end
      local saveMenu = CCMenu:createWithItem(saveItem)
      saveMenu:setPosition(ccp(contentWidth/2 + 200,btnY))
      saveMenu:setTouchPriority(-(self.layerNum-1)*20-3)
      contentLayer:addChild(saveMenu)
      saveMenu:setTag(13)

      local checkIconTb = {}
      local costIcon,costLb,timesLb
      local timesBtn
      self.activeNode = CCNode:create()
      self.activeNode:setPosition(0,0)
      contentLayer:addChild(self.activeNode)
      local cb = function()
        -- print("使用道具")
        require("luascript/script/game/scene/gamedialog/superEquipDialog/superEquipUsePropDialog")
        local td = superEquipUsePropDialog:new()
        local dialog = td:init(self.layerNum+1,CCSizeMake(540,400),self)
        sceneGame:addChild(dialog,self.layerNum+1) 
      end
      local costbtnY = costY+30
      if G_isIPad(1,2) == 1 then
        costbtnY = costY+25
      end
      
      local function updateCostShow()
        local costReward = superEquipVoApi:getMasterWashCost(self.washType)
        if costReward then
          if costIcon then
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(costReward.pic)
            if frame then
                costIcon:setDisplayFrame(frame)
            end
          else
            costIcon = CCSprite:createWithSpriteFrameName(costReward.pic)
            costIcon:setAnchorPoint(ccp(1,0.5))
            contentLayer:addChild(costIcon)
            costIcon:setTag(50)
            costIcon:setPosition(ccp(contentWidth/2, costY-40))
          end
          if costLb then
            costLb:setString(costReward.num)
          else
            costLb = GetTTFLabel(costReward.num,G_t5)
            costLb:setAnchorPoint(ccp(0,0.5))
            contentLayer:addChild(costLb)
            costLb:setTag(40)
            costLb:setPosition(costIcon:getPosition())
          end
          self:checkBuff(costReward, costLb)
          local hadNum = 0
          if costReward.key=="gems" then
              hadNum = playerVoApi:getGems()
          else
              hadNum = bagVoApi:getItemNumId(costReward.id)
          end
          if hadNum < costReward.num then
            costLb:setColor(G_ColorRed)
          else
            costLb:setColor(G_ColorWhite)
          end
        end

        local usedTimes = superEquipVoApi:getMasterWashTimes(self.washType)
        local maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.washType)
        local lastTimes = 0
        if maxTimes > usedTimes then
            lastTimes = maxTimes - usedTimes
        end
        local timesStr = getlocal("superEquip_master_wash_limitCurrent",{getlocal("superEquip_master_washType"..self.washType),lastTimes})
        if timesLb then
          timesLb:setString(timesStr)
        else
          timesLb = GetTTFLabel(timesStr,20)
          timesLb:setAnchorPoint(ccp(0.5,0.5))
          contentLayer:addChild(timesLb)
          timesLb:setTag(30)
          timesLb:setPosition(contentWidth/2, costY + 30)
          if G_isIPad(1,2) == 1 then
            timesLb:setPosition(contentWidth/2, costY + 25)
          end
        end
        if lastTimes == 0 then
            timesLb:setColor(G_ColorRed)
        else
            timesLb:setColor(G_ColorWhite)
        end

        timesBtn = G_addBtn(contentLayer,self.layerNum,ccp(contentWidth/2+20+timesLb:getContentSize().width/2,costbtnY),"","newUI_plusBtn.png","newUI_plusBtn.png",cb,{anchorCcp=ccp(0,0.5)})
        if G_isIPad(1,2) == 1 then
          timesBtn:setScale(0.8)
        end

        timesBtn:setVisible(self.washType == 2)

        self:updateActive(costY)
      end
      updateCostShow()
      local cfg = superEquipVoApi:getMasterWashCfg()
      local maxLen = SizeOfTable(cfg)
      local oneSpace = (contentWidth - 80)/maxLen
      for i=1,maxLen do
        local function checkClick(hd,fn,idx)
          self.washType = idx
          updateCostShow()
          self:updateActive(165)
          for j=1,maxLen do
            if j == self.washType then
               checkIconTb[j]:setVisible(true)
            else
               checkIconTb[j]:setVisible(false)
            end
          end
        end
        local checkBg = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",checkClick)
        checkBg:setAnchorPoint(ccp(0,0.5))
        checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
        checkBg:setPosition(ccp(80 + (i - 1) * oneSpace,checkY))
        contentLayer:addChild(checkBg)
        checkBg:setTag(i)

        local checkIcon = CCSprite:createWithSpriteFrameName("alien_stone_check_flag.png")
        checkIcon:setPosition(getCenterPoint(checkBg))
        checkBg:addChild(checkIcon)
        checkIcon:setTag(1)
        if i ~= self.washType then
          checkIcon:setVisible(false)
        end
        checkIconTb[i]=checkIcon

        local checkLabel = GetTTFLabelWrap(getlocal("superEquip_master_washType"..i),G_getLS(25,20),CCSize(oneSpace - checkIcon:getContentSize().width ,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        checkLabel:setAnchorPoint(ccp(0,0.5))
        checkLabel:setPosition(ccp(checkBg:getPositionX() + checkBg:getContentSize().width,checkY))
        contentLayer:addChild(checkLabel)
      end


      local iconStartX = contentLayer:getContentSize().width/2 - 120 * 2
      local cfg = superEquipVoApi:getMasterSUnlockCfg()
      if cfg then
        local function clickUnlockIcon(hd,fn,idx)
          smallDialog:showSEmasterUnlockDialog(nil,self.layerNum+1,idx-20)
        end
        for i=1,SizeOfTable(cfg) do
            local unlockIcon = LuaCCSprite:createWithSpriteFrameName("seMaster_unlock"..i..".png",clickUnlockIcon)
            unlockIcon:setPosition(ccp(iconStartX + 60 + (i - 1) * 120,contentLayer:getContentSize().height/2 + 140))
            contentLayer:addChild(unlockIcon)
            unlockIcon:setTag(20 + i)
            unlockIcon:setTouchPriority(-(self.layerNum-1)*20-4)

            local grayBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
            grayBgSp:setAnchorPoint(ccp(0.5,0.5))
            grayBgSp:setContentSize(unlockIcon:getContentSize())
            grayBgSp:setPosition(getCenterPoint(unlockIcon))
            unlockIcon:addChild(grayBgSp)
            grayBgSp:setTag(1)

            if cfg["q"..i].strNeed > masterMaxStrong then
              grayBgSp:setOpacity(180)
            else
              grayBgSp:setOpacity(0)
            end

            local unlockLb = GetTTFLabelWrap(getlocal("superEquip_master_unlock"..i),G_getLS(G_t6,20),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            unlockLb:setAnchorPoint(ccp(0.5,0.5))
            unlockLb:setPosition(ccp(unlockIcon:getPositionX(),unlockIcon:getPositionY() - unlockIcon:getContentSize().height/2 - unlockLb:getContentSize().height/2 - 6))
            contentLayer:addChild(unlockLb)
        end
      end
    end
    return contentLayer
end

function superEquipMasterWashDialog:checkBuff(costReward, costLb)
    local isGem=costReward.key=="gems"
    local tenParent=costLb:getParent()
    local xxsp = tolua.cast(tenParent:getChildByTag(51),"CCSprite")
    local xxlb = tolua.cast(tenParent:getChildByTag(52),"CCLabelTTF")
    local buffData = G_findBuffData("b13")
    if buffData and isGem then
        local costNum=math.ceil(costReward.num*(1-buffData.rate))
        if xxsp==nil or xxlb==nil then
            local oldX=costLb:getPositionX()
            local oldY=costLb:getPositionY()
            G_addSp(tenParent, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=costLb:getContentSize().width/4, tag=51})
            G_addLb(tenParent, ccp(oldX+60, oldY), costNum, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed, tag=52})
        else
            xxlb:setString(costNum)
        end
    else
        if xxsp then
            xxsp:removeFromParentAndCleanup(true)
            xxsp=nil
        end
        if xxlb then
            xxlb:removeFromParentAndCleanup(true)
            xxlb=nil
        end
    end
end

function superEquipMasterWashDialog:updateMasterAtt(masterIndex)
    local contentLayer = self.list[masterIndex]
    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    if masterVo == nil then
      do return end
    end
    local addSavedTb = masterVo.addSavedTb
    local addTb = masterVo.lastWashTb

    local function cellClick(hd,fn,index)
    end
    local bgWidth = contentLayer:getContentSize().width - 40
    local bgHeight = 280
    local bg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),cellClick)
    bg:setContentSize(CCSizeMake(bgWidth, bgHeight))
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setPosition(ccp(contentLayer:getContentSize().width/2, contentLayer:getContentSize().height/2 + 40))
    bg:setTag(5)
    contentLayer:addChild(bg,4)

    local baseType = superEquipVoApi:getSEMasterBaseAttributeType()
    local attPosY = bgHeight - 50
    for i=1,SizeOfTable(baseType) do
      local attType = baseType[i]
      local maxValue = superEquipVoApi:getMasterWashMaxValueByType(self.washType,attType)
      if maxValue then
        local cValue,value,addValue = 0,0,0
        if addSavedTb and addSavedTb[attType] then
           cValue = addSavedTb[attType]
        end
        if addTb and addTb[attType] then
          value = addTb[attType]
        end

        if value > 0 then
          addValue = (value * 1000 - cValue * 1000)/1000
          addValue = tonumber(string.format("%.4f",addValue))
        end

        local nameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..attType)..":",G_getLS(G_t4,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(ccp(20,attPosY))
        bg:addChild(nameLb,1)

        local timerSpriteBg=CCSprite:createWithSpriteFrameName("seMaster_barBg.png")
        timerSpriteBg:setAnchorPoint(ccp(0.5,0.5))
        timerSpriteBg:setPosition(ccp(bgWidth/2,attPosY))
        bg:addChild(timerSpriteBg,2)
        
        local addStartX = timerSpriteBg:getPosition() - timerSpriteBg:getContentSize().width/2
        if cValue and cValue > 0 then
          local percentSp1=CCSprite:createWithSpriteFrameName("seMaster_bar.png")
          percentSp1:setAnchorPoint(ccp(0,0.5))
          percentSp1:setPosition(addStartX,attPosY)
          bg:addChild(percentSp1,3)
          percentSp1:setScaleX(math.min(cValue/maxValue,1))

          addStartX = addStartX + percentSp1:getContentSize().width/maxValue * cValue
        end

        if addValue and addValue ~= 0 then
          local percentSp2
          if addValue > 0 then
            percentSp2=CCSprite:createWithSpriteFrameName("seMaster_barGreen.png")
            percentSp2:setAnchorPoint(ccp(0,0.5))
            percentSp2:setPosition(ccp(addStartX,attPosY))
            bg:addChild(percentSp2,4)
            percentSp2:setScaleX(math.min(maxValue - cValue,addValue)/maxValue)
          else
            percentSp2=CCSprite:createWithSpriteFrameName("seMaster_barRed.png")
            percentSp2:setAnchorPoint(ccp(1,0.5))
            percentSp2:setPosition(ccp(addStartX,attPosY))
            bg:addChild(percentSp2,4)
            percentSp2:setScaleX(math.min(cValue,math.abs(addValue))/maxValue)
          end
          if percentSp2 then
            local fadeIn = CCFadeTo:create(1.5,255)
            local fadeOut = CCFadeTo:create(1.5,80)
            local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
            percentSp2:runAction(CCRepeatForever:create(seq))
          end
        end
        
        local showStr1,showStr2,showStr3

        if attType ~= "troopsAdd"  and attType ~= "first" then
            showStr1 = (cValue * 100).."%%"
            showStr2 = (maxValue * 100).."%%"
            showStr3 = (addValue * 100).."%"
        else
            showStr1 = tostring(cValue)
            showStr2 = tostring(maxValue) 
            showStr3 = tostring(addValue)
        end

        local percentLb = GetTTFLabel(getlocal("scheduleChapter",{showStr1,showStr2}),G_t5)
        percentLb:setAnchorPoint(ccp(0.5,0.5))
        percentLb:setPosition(ccp(timerSpriteBg:getPositionX(),attPosY))
        bg:addChild(percentLb,5)

        local addLb = GetTTFLabel(showStr3,20)
        addLb:setAnchorPoint(ccp(0,0.5))
        addLb:setPosition(ccp(bgWidth - 90,attPosY))
        bg:addChild(addLb,6)
        if addValue > 0 then
          addLb:setColor(G_ownedColor)
        elseif addValue < 0 then
          addLb:setColor(G_ColorRed)
        end

        if addValue ~= 0 then
          local fadeIn = CCFadeTo:create(1.5,255)
          local fadeOut = CCFadeTo:create(1.5,80)
          local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
          addLb:runAction(CCRepeatForever:create(seq)) 
        end
        attPosY = attPosY - 40
      end
    end
end

function superEquipMasterWashDialog:updateMasterDetail(masterIndex)
  -- print("~~~~~~superEquipMasterWashDialog:updateMasterDetail: ", masterIndex,self.washType)
    --这里的刷新是局部刷新，减少渲染
    local contentLayer = self.list[masterIndex]
    if contentLayer then
      local masterId = self.showMasterList[masterIndex].id
      local masterVo = superEquipVoApi:getSEMasterData(masterId)
      if masterVo == nil then
        do return end
      end
      local masterPic = masterVo:getIconPic()
      local mIcon = tolua.cast(contentLayer:getChildByTag(6),"CCSprite")
      if mIcon and masterPic then
        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(masterPic)
        if frame then
            mIcon:setDisplayFrame(frame)
        end
      end

      local masterStrong = masterVo:getWashStrong()--强度
      local strongLb = tolua.cast(contentLayer:getChildByTag(10),"CCLabelTTF")
      if strongLb then
        strongLb:setString(getlocal("superEquip_master_washStrong",{masterStrong}))
      end

      if self.costShowTb then
        for k,v in pairs(self.costShowTb) do
          if v then
              local costReward = v[2]
              local hadNum = 0
              if costReward.key=="gems" then
                  hadNum = playerVoApi:getGems()
              else
                  hadNum = bagVoApi:getItemNumId(costReward.id)
              end
              local costLb = tolua.cast(v[1],"CCLabelTTF")
              costLb:setString(FormatNumber(hadNum))

              if hadNum < costReward.num then
                costLb:setColor(G_ColorRed)
              else
                costLb:setColor(G_ColorWhite)
              end
          end
        end
      end


      --刷新剩余试炼次数
      local timesLb = tolua.cast(contentLayer:getChildByTag(30),"CCLabelTTF")
      if timesLb then
        local usedTimes = superEquipVoApi:getMasterWashTimes(self.washType)
        local maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.washType)
        local lastTimes = 0
        if maxTimes > usedTimes then
            lastTimes = maxTimes - usedTimes
        end
        local timesStr = getlocal("superEquip_master_wash_limitCurrent",{getlocal("superEquip_master_washType"..self.washType),lastTimes})
        timesLb:setString(timesStr)
        if lastTimes == 0 then
            timesLb:setColor(G_ColorRed)
        else
            timesLb:setColor(G_ColorWhite)
        end
      end
      
      local costReward = superEquipVoApi:getMasterWashCost(self.washType)
      local costLb = tolua.cast(contentLayer:getChildByTag(40),"CCLabelTTF")
      self:checkBuff(costReward, costLb)
      if costLb and costReward then
          costLb:setString(costReward.num)
          local hadNum = 0
          if costReward.key=="gems" then
              hadNum = playerVoApi:getGems()
          else
              hadNum = bagVoApi:getItemNumId(costReward.id)
          end
          if hadNum < costReward.num then
            costLb:setColor(G_ColorRed)
          else
            costLb:setColor(G_ColorWhite)
          end
      end

      local costIcon = tolua.cast(contentLayer:getChildByTag(50),"CCSprite")
      if costIcon and costReward then
          local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(costReward.pic)
        if frame then
          costIcon:setDisplayFrame(frame)
        end
      end


      local cfg = superEquipVoApi:getMasterWashCfg()
      if cfg then
        local maxLen = SizeOfTable(cfg)
        for i=1,maxLen do
            local checkBg = tolua.cast(contentLayer:getChildByTag(i),"CCSprite")
            if checkBg then
              local checkIcon = tolua.cast(checkBg:getChildByTag(1),"CCSprite")
              if checkIcon then
                if i ~= self.washType then
                  checkIcon:setVisible(false)
                else
                  checkIcon:setVisible(true)
                end
              end
            end
        end
      end
      

      local masterStrongNotSaved = masterVo:getWashStrongNotSaved()
      local strongNotSavedLb=tolua.cast(contentLayer:getChildByTag(11),"CCLabelTTF")
      if masterStrongNotSaved == 0 then
        strongNotSavedLb:stopAllActions()
        strongNotSavedLb:setVisible(false)
      else
        masterStrongNotSaved = masterStrongNotSaved - masterStrong
        strongNotSavedLb:setVisible(true)
        if masterStrongNotSaved > 0 then
          strongNotSavedLb:setString("+"..tostring(masterStrongNotSaved))
          strongNotSavedLb:setColor(G_ownedColor)
        else
          strongNotSavedLb:setString(tostring(masterStrongNotSaved))
          strongNotSavedLb:setColor(G_ColorRed)
        end
        if strongLb then
            strongNotSavedLb:setPosition(ccp(strongLb:getPositionX() + strongLb:getContentSize().width/2 + 10,strongLb:getPositionY()))
        end
        local fadeIn = CCFadeTo:create(1.5,255)
        local fadeOut = CCFadeTo:create(1.5,0)
        local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
        strongNotSavedLb:runAction(CCRepeatForever:create(seq))         
      end
      local btnMenu = tolua.cast(contentLayer:getChildByTag(13),"CCMenu")
      local saveItem = tolua.cast(btnMenu:getChildByTag(113),"CCMenuItemSprite")
      if masterVo and masterVo.lastWashTb and SizeOfTable(masterVo.lastWashTb) > 0 then
        saveItem:setEnabled(true)
      else
        saveItem:setEnabled(false)
      end

      local cfg = superEquipVoApi:getMasterSUnlockCfg()
      for i=1,SizeOfTable(cfg) do
        local unlockIcon = tolua.cast(contentLayer:getChildByTag(20+i),"CCSprite")
        local grayBgSp = tolua.cast(unlockIcon:getChildByTag(1),"LuaCCScale9Sprite")
        if cfg["q"..i].strNeed > masterStrong then
          grayBgSp:setOpacity(180)
        else
          grayBgSp:setOpacity(0)
        end
      end

      local bg = tolua.cast(contentLayer:getChildByTag(5),"LuaCCScale9Sprite")
      if bg then
        bg:removeFromParentAndCleanup(true)
      end
      self:updateMasterAtt(masterIndex)
    end
end

function superEquipMasterWashDialog:gotoWashAuto(masterIndex)
  local masterId = self.showMasterList[masterIndex].id
  local masterVo = superEquipVoApi:getSEMasterData(masterId)
  if masterVo and masterVo:checkIfBattled() == true then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_battleTip"),30)
      do return end
  end

  local function callBack()
    self:update(masterIndex)
  end
  require "luascript/script/game/scene/gamedialog/purifying/begingPurifyingDialog"
  local td=begingPurifyingDialog:new(self,masterVo,nil,nil,callBack,2)
  local tbArr={}
  local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_master_washBegin"),true,self.layerNum+1)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function superEquipMasterWashDialog:gotoWash(masterIndex)
  local masterId = self.showMasterList[masterIndex].id
  local masterVo = superEquipVoApi:getSEMasterData(masterId)
  if masterVo and masterVo:checkIfBattled() == true then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_battleTip"),30)
      do return end
  end

  local function callBack()
    self:update(masterIndex)
  end

  local function sureHandler()
    local usedTimes = superEquipVoApi:getMasterWashTimes(self.washType)
    local maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.washType)
    if usedTimes >= maxTimes then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_wash_limitMax"),30)
    else
      superEquipVoApi:masterWash(masterVo.id,self.washType,callBack)
    end
  end
  if masterVo and masterVo:checkIfOneAttUp() == true then     
    smallDialog:showSureAndCancle("aD_smallBg.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),sureHandler,getlocal("dialog_title_prompt"),getlocal("superEquip_master_wash_noSave"),nil,self.layerNum+1,nil,nil,nil)
  else
    sureHandler()
  end
end

function superEquipMasterWashDialog:gotoSaveWashData(masterIndex)
  local masterId = self.showMasterList[masterIndex].id
  local masterVo = superEquipVoApi:getSEMasterData(masterId)
  if masterVo and (masterVo.lastWashTb and SizeOfTable(masterVo.lastWashTb) == 0) or (masterVo.lastWashTb == nil) then
    do return end
  end
  if masterVo and masterVo:checkIfBattled() == true then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_battleTip"),30)
      do return end
  end
  local function callBack()
    self:update(masterIndex,true)
  end
  local function gotoSaveHandler()
    superEquipVoApi:masterWashSave(masterVo.id,callBack)
  end

  if masterVo then--装备部队训练的时候如果训练度下降，保存的时候给个弹框提示，训练度下降是否仍要保存？
      local saved = masterVo:getWashStrong()
      local noSaved = masterVo:getWashStrongNotSaved()
      if noSaved < saved then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoSaveHandler,getlocal("dialog_title_prompt"),getlocal("superEquip_master_saveTip"),true,self.layerNum+1)
        do return end
      end
  end
  gotoSaveHandler()
end

function superEquipMasterWashDialog:update(masterIndex,save)
    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    self:updateMasterDetail(masterIndex)
    if self.parentDialog and self.parentDialog.update then
      self.parentDialog:update(masterIndex)
    end
    self:updateActive(165,save)
end

function superEquipMasterWashDialog:refresh()
  self:update(self.showIndex)
end

function superEquipMasterWashDialog:refreshType()
  -- 没有用，但不能删除，自动洗练要用到
end


function superEquipMasterWashDialog:tick()
end

function superEquipMasterWashDialog:updateActive(costY,save)
  if G_isIPad(1,2) == 1 then
    costY = 94
  end
  if acZbjldsVoApi:isOpen() then
    self.activeNode:removeAllChildrenWithCleanup(true)
    local vo = acZbjldsVoApi:getAcVo()
    local cfg = acZbjldsVoApi:getCfg()
    if vo and self.washType == 2 then
      local _,status = vo:getLeftTime()
      if status ~= 2 then
        local curTimes = vo and vo.v or 0
        local maxTimes = acZbjldsVoApi:getUpTotalNum()
        local str1
        if vo.v > 0 and vo.v % maxTimes == 0 and save == nil then
          str1 = getlocal("ac_zbjlds_record_up")
        else
          curTimes = vo.v % acZbjldsVoApi:getUpTotalNum()
          str1 = getlocal("ac_zbjlds_accessoryDesc",{maxTimes-curTimes,curTimes,maxTimes})
        end
        local scaleY = 1
        if G_isIPad(1,2) == 1 then
          scaleY = 0.8
        end
        G_addSp(self.activeNode,ccp(320, costY-5),"ac_zbjlds_textBg.png",{anchorCcp=ccp(0.5,0.5),scaleY=scaleY})
        local activeLb = G_addWrapLb(self.activeNode,ccp(320, costY-5),str1,G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        G_addInfoBtn(self.activeNode,self.layerNum,ccp(40,costY-5),4,"ac_zbjlds_tab1_info",{anchorCcp=ccp(0.5,0.5),paramTb={{},{},{cfg.time},{}}})
        local gotoAc = function()
          acZbjldsVoApi:showMainDialog(self.layerNum+1)
        end
        G_addBtn(self.activeNode,self.layerNum,ccp(600,costY-5),"","newUI_goto.png","newUI_goto.png",gotoAc,{anchorCcp=ccp(0.5,0.5)})
      end
    end
  end
end

function superEquipMasterWashDialog:dispose()
    self.parentDialog = nil
    self.list=nil
    self.showMasterList = nil--当前展示的装备大师列表
    self.masterLayer = nil
    self.washType = nil
    self.showIndex = nil
    self.costShowTb = nil
    self=nil
end