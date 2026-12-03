--装备大师面板
superEquipMasterDialog=commonDialog:new()

function superEquipMasterDialog:new(parentDialog,showIndex)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parentDialog = parentDialog
    self.list=nil
    self.showMasterList = nil--当前展示的装备大师列表
    self.masterLayer = nil
    self.showSkillList = nil
    self.showIndex = showIndex--显示第几个大师
    return nc
end
--设置对话框里的tableView
function superEquipMasterDialog:initTableView()
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth+4,G_VisibleSizeHeight))
  self.panelLineBg:setAnchorPoint(ccp(0,0))
  self.panelLineBg:setPosition(ccp(-2,0))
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
      local infoTb = {" ",getlocal("superEquip_master_info4"),getlocal("superEquip_master_info3"),getlocal("superEquip_master_info2"),getlocal("superEquip_master_info1")," "}
      local tabColor = {}

      local sd=smallDialog:new()
      local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,infoTb,tipsSize,tabColor)
      sceneGame:addChild(dialogLayer,self.layerNum+1)
      dialogLayer:setPosition(ccp(0,0))
  end

  local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",onTouchInfo,11,nil,nil)
  infoItem:setAnchorPoint(ccp(1,1))
  local infoBtn = CCMenu:createWithItem(infoItem)
  infoBtn:setPosition(ccp(bg:getContentSize().width - 20,bg:getContentSize().height - 20))
  infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  bg:addChild(infoBtn)
end

--用户处理特殊需求,没有可以不写此方法
function superEquipMasterDialog:doUserHandler()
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
          self:updateMasterPos(i)
          self:updateMasterAdd(i)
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
end

function superEquipMasterDialog:initMasterDetail(masterIndex)
    local contentLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    local contentWidth = G_VisibleSizeWidth
    local contentHeight = G_VisibleSizeHeight-115
    contentLayer:setContentSize(CCSizeMake(contentWidth,contentHeight))

    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    if masterVo then
      local masterPic = masterVo:getIconPic()
      local masterName = masterVo:getName()
      local masterStrong = masterVo:getSEMasterStrong()--强度
      local isBattle = masterVo:checkIfBattled()
      if isBattle == true then
        masterName= masterName.."("..getlocal("superEquip_battle")..")"
      end
      local skillTb = masterVo:getSkillTb()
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

      local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{masterStrong}),G_t5,CCSizeMake(contentWidth - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
      strongLb:setAnchorPoint(ccp(0.5,1))
      strongLb:setPosition(ccp(contentWidth/2,nameBg:getPositionY() - nameBg:getContentSize().height + 5))
      contentLayer:addChild(strongLb,3)
      strongLb:setTag(20)

      local addTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
      addTitleBg:setAnchorPoint(ccp(0.5,1))
      addTitleBg:setPosition(ccp(contentWidth/2,contentHeight/2 - 45  + 95))
      contentLayer:addChild(addTitleBg,7)

      local addTitlelb = GetTTFLabelWrap(getlocal("superEquip_master_add"),G_t10,CCSizeMake(contentWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
      addTitlelb:setAnchorPoint(ccp(0.5,1))
      addTitlelb:setPosition(ccp(addTitleBg:getContentSize().width/2,addTitleBg:getContentSize().height - 5))--标题占用30像素
      addTitleBg:addChild(addTitlelb)

      
      local function cellClick(hd,fn,index)
      end
      local skillBgHeight = 200
      if G_isIphoneX() == true then
        skillBgHeight = 300
      elseif G_isIphone5()==true then
        skillBgHeight = 280
      end
      local skillBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),cellClick)
      skillBg:setContentSize(CCSizeMake(contentWidth-40, skillBgHeight))
      skillBg:setAnchorPoint(ccp(0.5,0))
      skillBg:setPosition(ccp(contentWidth/2, 80))
      skillBg:setTag(15)
      contentLayer:addChild(skillBg,8)

      local skillTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
      skillTitleBg:setAnchorPoint(ccp(0.5,1))
      skillTitleBg:setPosition(ccp(contentWidth/2,skillBg:getPositionY() + skillBgHeight))
      contentLayer:addChild(skillTitleBg,9)

      local skillTitlelb = GetTTFLabelWrap(getlocal("superEquip_master_skill"),G_t10,CCSizeMake(contentWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
      skillTitlelb:setAnchorPoint(ccp(0.5,1))
      skillTitlelb:setPosition(ccp(skillTitleBg:getContentSize().width/2, skillTitleBg:getContentSize().height - 5))
      skillTitleBg:addChild(skillTitlelb)

      self.showSkillList = {}
      if skillTb then
        local skillLen = SizeOfTable(skillTb)
        for i=1,skillLen do
          local skillId = skillTb[i][1] --  显示装备的技能信息
          local skillLv = skillTb[i][2]
          local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillId,skillLv),G_t4)
          local skillDescLb = GetTTFLabelWrap(superEquipVoApi:getEquipSkillDesById(skillId,skillLv),G_t6,CCSizeMake(skillBg:getContentSize().width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
          table.insert(self.showSkillList,{skillNameLb,skillDescLb})
        end
      end

      local function eventHandler(handler,fn,idx,cel)
         if fn=="numberOfCellsInTableView" then
            if self.showSkillList then
             return SizeOfTable(self.showSkillList)
            end
            return 0
         elseif fn=="tableCellSizeForIndex" then
             local nameLb = self.showSkillList[idx+1][1]
             local descLb = self.showSkillList[idx+1][2]
             return  CCSizeMake(skillBg:getContentSize().width,nameLb:getContentSize().height + descLb:getContentSize().height)
         elseif fn=="tableCellAtIndex" then
              local cell=CCTableViewCell:new()
              cell:autorelease()

              local nameLb = self.showSkillList[idx+1][1]
              local descLb = self.showSkillList[idx+1][2]
              local totalH = nameLb:getContentSize().height + descLb:getContentSize().height
              nameLb:setAnchorPoint(ccp(0,1))
              nameLb:setPosition(ccp(20,totalH))
              cell:addChild(nameLb)

              local icon = CCSprite:createWithSpriteFrameName("seMaster_point.png")
              cell:addChild(icon)
              icon:setPosition(ccp(10,totalH - nameLb:getContentSize().height/2))

              descLb:setAnchorPoint(ccp(0,0))
              descLb:setPosition(ccp(20,0))
              cell:addChild(descLb)
              return cell
         elseif fn=="ccTouchBegan" then
             self.isMoved=false
             return true
         elseif fn=="ccTouchMoved" then
             self.isMoved=true
         elseif fn=="ccTouchEnded"  then
         end
      end

      local hd= LuaEventHandler:createHandler(eventHandler)
      local skillTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(contentWidth-40,skillBgHeight-40),nil)
      skillBg:setTouchPriority(-(self.layerNum-1)*20-1)
      skillTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
      skillTv:setPosition(ccp(0,0))
      skillBg:addChild(skillTv)
      skillTv:setMaxDisToBottomOrTop(120)
      skillTv:setTag(1)

      local function gotoWash(tag,object)
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          superEquipVoApi:showEquipMasterWashDialog(self.layerNum+1,self,tag)
          -- 引导下一步
          if(otherGuideMgr and otherGuideMgr.isGuiding)then
              otherGuideMgr:toNextStep()
          end
      end
      local washItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",gotoWash,masterIndex,getlocal("superEquip_master_wash"),25,101)
      local washMenu=CCMenu:createWithItem(washItem)
      washMenu:setPosition(ccp(contentWidth/2,40))
      washMenu:setTouchPriority(-(self.layerNum-1)*20-3)
      contentLayer:addChild(washMenu)
      washMenu:setTag(masterIndex)
    end
    return contentLayer
end

function superEquipMasterDialog:updateMasterPos(masterIndex)
    local contentLayer = self.list[masterIndex]
    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    local masterEquiped
    local equipedColor = {0,0,0,0,0,0}
    if masterVo then
      masterEquiped = masterVo.posTb--装备位信息
    end

    local function cellClick(hd,fn,index)
    end
    local equipBgWidth = contentLayer:getContentSize().width - 40
    local equipBgHeight = 150
    local bgPosY = contentLayer:getContentSize().height - 220
    if G_isIphoneX() == true then
      bgPosY = bgPosY - 110
    elseif G_isIphone5()==true then
      bgPosY = bgPosY - 80
    end

    local equipBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_pos_box.png",CCRect(69, 69, 2, 2),cellClick)
    equipBg:setContentSize(CCSizeMake(equipBgWidth, equipBgHeight))
    equipBg:setAnchorPoint(ccp(0.5,1))
    equipBg:setPosition(ccp(contentLayer:getContentSize().width/2, bgPosY))
    equipBg:setTag(5)
    contentLayer:addChild(equipBg,4)
    
    local function clickPosIcon(object,fn,tag)
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local equipId
      if masterEquiped and masterEquiped[tag] then
        equipId = masterEquiped[tag]
      end
      if equipId and equipId ~= 0 then
        self:gotoUnSetSuperEquip(masterVo.id,tag,masterIndex)
      else
        self:gotoSetSuperEquip(masterVo.id,tag,masterIndex)
      end
    end

    local max = superEquipVoApi:getSEMasterMaxPos()
    local oneSpace = 170
    local startX = equipBgWidth/2 - (oneSpace * max)/2
    for i=1,max do
      local equipId
      if masterEquiped and masterEquiped[i] then
        equipId = masterEquiped[i]
      end

      local pic,addBtn,addBtnScale
      if equipId and equipId ~= 0 then
        local equipCfg = superEquipVoApi:getEquipCfgById(equipId)
        if equipCfg then
          if equipCfg.color == 1 then
            pic = "tactical_posBg_gray.png"
          elseif equipCfg.color == 2 then
            pic = "tactical_posBg_green.png"
          elseif equipCfg.color == 3 then
            pic = "tactical_posBg_blue.png"
          elseif equipCfg.color == 4 then
            pic = "tactical_posBg_purple.png"
          elseif equipCfg.color == 5 then
            pic = "tactical_posBg_orange.png"
          elseif equipCfg.color == 6 then
            pic = "seMaster_posBg_red.png"
          end
          equipedColor[equipCfg.color] = equipedColor[equipCfg.color] + 1
          local equipPic = superEquipVoApi:getSuperEquipPicNameById(equipId)
          if equipPic then
            addBtn = CCSprite:createWithSpriteFrameName(equipPic)
            addBtnScale = 0.6
          end
        end  
      end
      if pic == nil then
        pic = "seMaster_posBg_gray.png"
        local isUnlock = superEquipVoApi:checkIfPosUnlock(masterVo.id,i)
        if isUnlock == false then
          addBtn = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
        else
          addBtn = CCSprite:createWithSpriteFrameName("seMaster_addBtn.png")
        end
      end

      local posIcon = LuaCCSprite:createWithSpriteFrameName(pic,clickPosIcon)
      posIcon:setTag(i)
      posIcon:setAnchorPoint(ccp(0.5,0.5))
      posIcon:setPosition(ccp(startX + oneSpace/2,equipBgHeight/2))
      posIcon:setScale(110/posIcon:getContentSize().height)
      posIcon:setTouchPriority((-(self.layerNum-1)*20-2))
      equipBg:addChild(posIcon)

      if addBtn then
        posIcon:addChild(addBtn)
        addBtn:setAnchorPoint(ccp(0.5,0.5))
        addBtn:setPosition(getCenterPoint(posIcon))
        if addBtnScale then
          addBtn:setScale(addBtnScale)
        end
      end
      
      if equipId == nil or equipId == 0 then
        local posIndexIcon = CCSprite:createWithSpriteFrameName("seMaster_posIcon_"..i..".png")
        posIcon:addChild(posIndexIcon)
        posIndexIcon:setAnchorPoint(ccp(0.5,0.5))
        posIndexIcon:setPosition(97,8)
      end

      startX = startX + oneSpace
    end
    local activateId = superEquipVoApi:getMasterActivateIdByColorTb(equipedColor)
    local effectPic
    if activateId then
      effectPic = "seMaster_icon_"..activateId..".png"
    else
      effectPic = "seMaster_icon_e1.png"
    end

    local function clickEffectBtn()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local descTb =  self:getSEMasterActivateDesTb(activateId)
      smallDialog:showSEmasterPosDialog("aD_smallBg.png",CCSizeMake(530,500),CCRect(134,100,2,1),nil,self.layerNum+1,getlocal("superEquip_master_activateTitle"),getlocal("superEquip_master_activateTip"),descTb)
    end
    local effectIcon = LuaCCSprite:createWithSpriteFrameName(effectPic,clickEffectBtn)
    effectIcon:setAnchorPoint(ccp(1,1))
    effectIcon:setPosition(ccp(equipBgWidth-15,equipBgHeight-15))
    effectIcon:setTouchPriority(-(self.layerNum-1)*20-4)
    equipBg:addChild(effectIcon)
    if activateId == nil then
      effectIcon:setColor(G_ColorGray)
    end
end

function superEquipMasterDialog:updateMasterAdd(masterIndex)
    local contentLayer = self.list[masterIndex]
    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    if masterVo == nil then
      do return end
    end
    local equipCfg = superEquipVoApi:getEquipCfgById(masterVo.type)

    local addBgWidth = contentLayer:getContentSize().width - 40
    local addBgHeight = 190
    local function cellClick(hd,fn,index)
    end
    local addBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),cellClick)
    addBg:setContentSize(CCSizeMake(addBgWidth, addBgHeight))
    addBg:setAnchorPoint(ccp(0.5,0.5))
    addBg:setPosition(ccp(contentLayer:getContentSize().width/2, contentLayer:getContentSize().height/2 - 45))
    addBg:setTag(10)
    contentLayer:addChild(addBg,6)
    
    local startY = addBgHeight - 32

    local keyToTitle = superEquipVoApi:getSEMasterAttributeType()
    local len = SizeOfTable(keyToTitle)
    local hang = math.ceil(len/2)
    local hangSpace = 25
    for i=1,hang do
      for j=1,2 do
        local index = (i - 1) * 2 + j
        if index <= len then
            local addType = keyToTitle[index]
            local typeLb=GetTTFLabel(getlocal("superEquip_attUp_"..addType)..":",G_getLS(22,18))
            typeLb:setAnchorPoint(ccp(0,0.5))
            typeLb:setPosition(ccp(30 + (j - 1) * (G_VisibleSizeWidth/2),startY - hangSpace/2 -(i-1) * hangSpace))
            typeLb:setColor(G_subTitleColor)
            addBg:addChild(typeLb)

            local showValue = masterVo:getAttValueByType(addType)
            local valueSize = G_t5

            if showValue > 0 then
              valueSize = G_t13
            end

            local valueLb=GetTTFLabel(redEquipVoApi:getEffectValueStr(addType,showValue,nil,nil,4),valueSize)
            valueLb:setAnchorPoint(ccp(0,0.5))
            valueLb:setPosition(ccp(typeLb:getPositionX()+typeLb:getContentSize().width + 3,typeLb:getPositionY()))
            addBg:addChild(valueLb)
        end
      end
    end 
end

function superEquipMasterDialog:updateMasterDetail(masterIndex)
    -- print("~~~~~~updateMasterDetail: ", masterIndex)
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
      
      local skillTb--技能信息
      if masterVo then
        skillTb = masterVo:getSkillTb()
      end
      
      local newStrong = masterVo:getSEMasterStrong()
      local strongLb = tolua.cast(contentLayer:getChildByTag(20),"CCLabelTTF")
      strongLb:setString(getlocal("superEquip_infoStrong",{newStrong}))

      local equipBg = tolua.cast(contentLayer:getChildByTag(5),"LuaCCScale9Sprite")
      if equipBg then
        equipBg:removeFromParentAndCleanup(true)
        equipBg = nil
      end
      self:updateMasterPos(masterIndex)
      
      local addBg = tolua.cast(contentLayer:getChildByTag(10),"LuaCCScale9Sprite")
      if addBg then
        addBg:removeFromParentAndCleanup(true)
        addBg = nil
      end
      self:updateMasterAdd(masterIndex)

      --刷新技能面板
      local skillBg = tolua.cast(contentLayer:getChildByTag(15),"LuaCCScale9Sprite")
      if skillBg then
        local skillTv = tolua.cast(skillBg:getChildByTag(1),"LuaCCTableView")
        if skillTv then
          self.showSkillList = {}
          if skillTb then
            local skillLen = SizeOfTable(skillTb)
            for i=1,skillLen do
              local skillId = skillTb[i][1] --  显示装备的技能信息
              local skillLv = skillTb[i][2]
              local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillId,skillLv),G_t4)
              local skillDescLb = GetTTFLabelWrap(superEquipVoApi:getEquipSkillDesById(skillId,skillLv),G_t6,CCSizeMake(skillBg:getContentSize().width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
              table.insert(self.showSkillList,{skillNameLb,skillDescLb})
            end
          end
          skillTv:reloadData()
        end
      end
    end
end

function superEquipMasterDialog:gotoSetSuperEquip(masterId,posIndex,masterIndex)
  local isUnlock,needWashStrong = superEquipVoApi:checkIfPosUnlock(masterId,posIndex)
  if isUnlock == false then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_posLock",{needWashStrong,posIndex}),30)
      do return end
  end
  local masterVo = superEquipVoApi:getSEMasterData(masterId)
  if masterVo and masterVo:checkIfBattled() == true then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_battleTip"),30)
      do return end
  end

  local function updateMasterShow()
    self:update(masterIndex)
  end
  local function goToSet(equipId)
    if equipId then
      superEquipVoApi:masterSetEquip(masterId,equipId,posIndex,updateMasterShow)
    end
  end
  superEquipVoApi:showMainDialog(self.layerNum+1,5,goToSet,nil,masterId)
end

function superEquipMasterDialog:gotoUnSetSuperEquip(masterId,posIndex,masterIndex)
  local masterVo = superEquipVoApi:getSEMasterData(masterId)  
  local equipId = superEquipVoApi:getSEMasterPosEquipId(masterId,posIndex)
  if equipId then
    local function updateMasterShow()
      self:update(masterIndex)
    end
    local function callBack()
      if masterVo and masterVo:checkIfBattled() == true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_battleTip"),30)
        do return end
      end
      superEquipVoApi:masterUnSetEquip(masterId,posIndex,updateMasterShow)
    end
    
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
    local smallDialog=superEquipInfoDialog:new()
    smallDialog:init(self.layerNum+ 1,equipId,6,callBack)
  end
end

function superEquipMasterDialog:update(masterIndex)
    self:updateMasterDetail(masterIndex)
    if self.parentDialog and self.parentDialog.updateList then
      self.parentDialog:updateList()
    end
end

function superEquipMasterDialog:getSEMasterActivateDesTb(activateId)
    if activateId then
      activateId = tonumber(RemoveFirstChar(activateId))
    end
    local descTb = {}
    local activateCfg = superEquipVoApi:getSEMasterActivateCfg()
    if activateCfg then
        local attType = superEquipVoApi:getSEMasterAttributeType()
        local function getAddStr(addCfg)
            local str
            for i=1,SizeOfTable(attType) do
                if addCfg[attType[i]] then
                    local newStr
                    if attType[i] == "troopsAdd" or attType[i] == "first" then
                        newStr = getlocal("superEquip_attUp_"..attType[i]).."+".. addCfg[attType[i]]
                    else
                        local newNum = tonumber(addCfg[attType[i]])
                        newStr = getlocal("superEquip_attUp_"..attType[i]).."+".. (newNum * 100) .."%%"
                    end
                    if str then
                        str = str .. "、" .. newStr
                    else
                        str = newStr
                    end
                end
            end
            return str
        end
        for k,v in pairs(activateCfg) do
            local addStr = getAddStr(v.attUp)
            local desc = getlocal("superEquip_master_activateDes",{v.numNeed,addStr})
            if activateId and activateId >= tonumber(RemoveFirstChar(k)) then
              descTb[tonumber(RemoveFirstChar(k))] = {desc,1}
            else
              descTb[tonumber(RemoveFirstChar(k))] = {desc,0}
            end
        end
    end
    return descTb
end


function superEquipMasterDialog:tick()
end

function superEquipMasterDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/seMaster_bg.jpg")
    self.list = nil
    self.showMasterList = nil
    self.masterLayer = nil
    self.showSkillList = nil
    self=nil
end




