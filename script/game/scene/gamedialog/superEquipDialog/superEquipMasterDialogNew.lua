--装备大师面板
superEquipMasterDialogNew=commonDialog:new()

function superEquipMasterDialogNew:new(parentDialog,showIndex)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.parentDialog = parentDialog
    nc.list=nil
    nc.showMasterList = nil--当前展示的装备大师列表
    nc.masterLayer = nil
    nc.showSkillList = {}
    nc.showIndex = showIndex--显示第几个大师
    nc.noSkillLb = {}
    return nc
end
--设置对话框里的tableView
function superEquipMasterDialogNew:initTableView()

    self.panelLineBg:setVisible(false)

    local bg = G_addSp_noPlist(self.bgLayer, "public/superEquip/seMaster_bg1.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/defenceEnemy/acDE_tab2_botBg.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0), childNum=0})
    
    local paramTb = {}
    G_addInfoBtn(bg, self.layerNum, ccp(G_getW(bg)-20, G_getH(bg)-20), 4, "superEquip_master_info",{touchNum=6,anchorCcp=ccp(1,1), paramTb=paramTb, childNum=1})

    local function refreshListener(event,data)
        if self:checkCanRefresh() then
            self:updateMasterDetail(self.showIndex)
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("seMaster.main.refresh",refreshListener)
end

--用户处理特殊需求,没有可以不写此方法
function superEquipMasterDialogNew:doUserHandler()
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
          self.bgLayer:addChild(layer,1)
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
      local posY=G_VisibleSizeHeight - 262
      local leftBtnPos=ccp(25,posY)
      local rightBtnPos=ccp(G_VisibleSizeWidth-25,posY)
      self.masterLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,self.showIndex,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,checkBound,nil,nil,"seMaster_new_arrow.png")
      updateBtnByPage(self.showIndex)
    end
end

function superEquipMasterDialogNew:initMasterDetail(masterIndex)
    local contentLayer=CCLayer:create()
    local contentWidth = G_VisibleSizeWidth
    local contentHeight = G_VisibleSizeHeight-80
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
      mIcon:setAnchorPoint(ccp(0.5,0.5))
      mIcon:setPosition(ccp(contentWidth/2,contentHeight-200))
      contentLayer:addChild(mIcon,1)
      mIcon:setTag(6)

      local nameBgPosY = contentHeight - G_is5x(350, 270)
      local nameBg=CCSprite:createWithSpriteFrameName("seMaster_new_nameBg.png")
      nameBg:setAnchorPoint(ccp(0.5,0.5))
      nameBg:setPosition(ccp(contentWidth/2,nameBgPosY))
      contentLayer:addChild(nameBg,2)

      local nameLb=GetTTFLabelWrap(masterName,G_getLS(22,20),CCSizeMake(G_getW(nameBg)+30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      nameLb:setAnchorPoint(ccp(0.5,0.5))
      nameLb:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2))
      nameBg:addChild(nameLb)
      if isBattle == true then
        nameLb:setColor(ccc3(243,209,92))
      end

      local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{masterStrong}),20,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
      strongLb:setAnchorPoint(ccp(0.5,1))
      strongLb:setPosition(ccp(contentWidth/2,nameBg:getPositionY() - nameBg:getContentSize().height/2 - 5))
      contentLayer:addChild(strongLb,3)
      strongLb:setTag(20)

        local function upHandler(tag,object)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            superEquipVoApi:showEquipMasterUpDialog(self.layerNum+1,self,masterId)
        end
        local upItem=GetButtonItem6("BtnRechargeSmall.png",upHandler,getlocal("seMasterUp_btn"),G_getLS(20,16))
        upItem:setAnchorPoint(ccp(0.5, 0.5))
        upItem:setPosition(contentWidth*3/4-20, G_SH-80-G_is5x(350, 300)-80)

      local skillBgPosY = contentHeight - G_is5x(720, 650)
      skillBgHeight = skillBgPosY
      local skillBg = G_addScale9Sp(contentLayer, ccp(contentWidth/2,skillBgPosY), "seMaster_new_header1.png", CCRect(0, 52, 636, 3), CCSizeMake(636, skillBgHeight), {anchorCcp=ccp(0.5,1), childNum=8,tag=15})

      local skillTitlelb = GetTTFLabelWrap(getlocal("superEquip_master_skill"),G_t10,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      skillTitlelb:setAnchorPoint(ccp(0.5,0.5))
      skillTitlelb:setPosition(ccp(skillBg:getContentSize().width/2, skillBg:getContentSize().height - 20))
      skillBg:addChild(skillTitlelb)

      self.showSkillList[masterIndex] = {}
      if skillTb then
        local skillLen = SizeOfTable(skillTb)
        for i=1,skillLen do
          local skillId = skillTb[i][1] --  显示装备的技能信息
          local skillLv = skillTb[i][2]
          local skillPos = skillTb[i][#skillTb[i]] -- 最后一位代表装备号位
          local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillId,skillLv),22)
          skillNameLb:setColor(G_subTitleColor)
          local skillDescLb = GetTTFLabelWrap(superEquipVoApi:getEquipSkillDesById(skillId,skillLv),G_getLS(20,16),CCSizeMake(skillBg:getContentSize().width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
          local tmp = {skillNameLb,skillDescLb}
          if superEquipVoApi:checkMasterSkillActived(skillPos,masterId) == false then
            local unActivedLb = GetTTFLabel(getlocal("ac_zjdz_lab5",{getlocal("not_effect")}),22)
            unActivedLb:setColor(G_ColorRedFlower)
            table.insert(tmp,unActivedLb)
          end
          table.insert(self.showSkillList[masterIndex],tmp)
        end
      end

      local function eventHandler(handler,fn,idx,cel)
         if fn=="numberOfCellsInTableView" then
            if self.showSkillList[masterIndex] then
             return SizeOfTable(self.showSkillList[masterIndex])
            end
            return 0
         elseif fn=="tableCellSizeForIndex" then
             local nameLb = self.showSkillList[masterIndex][idx+1][1]
             local descLb = self.showSkillList[masterIndex][idx+1][2]
             return  CCSizeMake(skillBg:getContentSize().width,nameLb:getContentSize().height + descLb:getContentSize().height + 20)
         elseif fn=="tableCellAtIndex" then
              local cell=CCTableViewCell:new()
              cell:autorelease()

              local nameLb = self.showSkillList[masterIndex][idx+1][1]
              local descLb = self.showSkillList[masterIndex][idx+1][2]
              local noAcitvedLb = self.showSkillList[masterIndex][idx+1][3]
              local totalH = nameLb:getContentSize().height + descLb:getContentSize().height + 10
              nameLb:setAnchorPoint(ccp(0,1))
              nameLb:setPosition(ccp(30,totalH-4))
              cell:addChild(nameLb)

              if noAcitvedLb ~= nil then
                  noAcitvedLb:setAnchorPoint(ccp(0,0.5))
                  noAcitvedLb:setPosition(G_getPx(nameLb)+G_getW(nameLb)+5,G_getPy(nameLb)-G_getH(nameLb)/2)
                  cell:addChild(noAcitvedLb)
              end

              local icon = CCSprite:createWithSpriteFrameName("seMaster_point.png")
              cell:addChild(icon)
              icon:setPosition(ccp(20,G_getPy(nameLb) - nameLb:getContentSize().height/2))

              descLb:setAnchorPoint(ccp(0,0))
              descLb:setPosition(ccp(30,0))
              cell:addChild(descLb)
              return cell
         elseif fn=="ccTouchBegan" then
             return true
         elseif fn=="ccTouchMoved" then
         elseif fn=="ccTouchEnded"  then
         end
      end

      local hd= LuaEventHandler:createHandler(eventHandler)
      local skillTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(contentWidth,skillBgHeight-50-10),nil)
      skillBg:setTouchPriority(-(self.layerNum-1)*20-1)
      skillTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
      skillTv:setPosition(ccp(0,15))
      skillBg:addChild(skillTv)
      skillTv:setMaxDisToBottomOrTop(50)
      skillTv:setTag(1)

      self.noSkillLb[masterIndex] = G_addWrapLb(skillBg, ccp(skillBg:getContentSize().width/2,(skillBg:getContentSize().height - 40)/2), getlocal("serverWarLocal_noData"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
      if G_isNull(self.noSkillLb[masterIndex]) == false then
          if self.showSkillList[masterIndex] and SizeOfTable(self.showSkillList[masterIndex]) > 0 then
              self.noSkillLb[masterIndex]:setVisible(false)
          else
              self.noSkillLb[masterIndex]:setVisible(true)
          end
      end

      local function gotoWash(tag,object)
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)

          superEquipVoApi:showEquipMasterWashDialog(self.layerNum+1,self,masterIndex)
          -- 引导下一步
          if(otherGuideMgr and otherGuideMgr.isGuiding)then
              otherGuideMgr:toNextStep()
          end
      end
      local washItem=GetButtonItem6("BtnRechargeSmall.png",gotoWash,getlocal("superEquip_master_wash"),G_getLS(20,16))
      washItem:setAnchorPoint(ccp(0.5,0.5))
      washItem:setPosition(contentWidth/4+20,G_getPy(upItem))

      local washMenu=CCMenu:createWithItem(washItem)
      washMenu:addChild(upItem)
      washMenu:setPosition(0,0)
      washMenu:setTouchPriority(-(self.layerNum-1)*20-6)
      contentLayer:addChild(washMenu)
    end
    return contentLayer
end

function superEquipMasterDialogNew:updateMasterPos(masterIndex)
    local contentLayer = self.list[masterIndex]
    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    local masterEquiped
    local equipedColor = {0,0,0,0,0,0}
    if masterVo then
      masterEquiped = masterVo.posTb--装备位信息
    end

    local equipBgHeight = 350
    local equipPosTb = {ccp(122,equipBgHeight-86),ccp(122,equipBgHeight-190),ccp(122,equipBgHeight-298),ccp(519,equipBgHeight-116),ccp(519,equipBgHeight-266)}
    local equipBg = CCLayer:create()
    equipBg:setContentSize(CCSizeMake(G_getW(contentLayer), equipBgHeight))
    equipBg:setAnchorPoint(ccp(0,0))
    equipBg:setPosition(ccp(0, G_getH(contentLayer)-equipBgHeight))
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
      posIcon:setPosition(equipPosTb[i])
      posIcon:setScale(90/posIcon:getContentSize().height)
      posIcon:setTouchPriority((-(self.layerNum-1)*20-2))
      equipBg:addChild(posIcon,2)

      G_addSp(equipBg, equipPosTb[i], "seMaster_new_bgColor"..(i>3 and 2 or 1)..".png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})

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
        posIndexIcon:setPosition(97,12)
      end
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
      smallDialog:showSEmasterPosDialog("aD_smallBg.png",CCSizeMake(530,G_getLS(550,650)),CCRect(134,100,2,1),nil,self.layerNum+1,getlocal("superEquip_master_activateTitle"),getlocal("superEquip_master_activateTip"),descTb)
    end
    local effectIcon = LuaCCSprite:createWithSpriteFrameName(effectPic,clickEffectBtn)
    effectIcon:setAnchorPoint(ccp(1,1))
    effectIcon:setPosition(ccp(G_getW(contentLayer)-15,G_is5x(0, 30)))
    effectIcon:setTouchPriority(-(self.layerNum-1)*20-6)
    equipBg:addChild(effectIcon)
    if activateId == nil then
      effectIcon:setColor(G_ColorGray)
    end
end

function superEquipMasterDialogNew:updateMasterAdd(masterIndex)
    local contentLayer = self.list[masterIndex]
    local masterId = self.showMasterList[masterIndex].id
    local masterVo = superEquipVoApi:getSEMasterData(masterId)
    if masterVo == nil then
      do return end
    end
    local equipCfg = superEquipVoApi:getEquipCfgById(masterVo.type)

    local addBgWidth = 636
    local addBgHeight = 235
    local attBgPosY = G_getH(contentLayer) - G_is5x(480, 415)
    local addBg = G_addScale9Sp(contentLayer, ccp(G_getW(contentLayer)/2,attBgPosY), "seMaster_new_header1.png", CCRect(0, 52, 636, 3), CCSizeMake(addBgWidth, addBgHeight), {anchorCcp=ccp(0.5,1), childNum=6, tag=10})
    G_addWrapLb(addBg, ccp(addBg:getContentSize().width/2,addBg:getContentSize().height - 20), getlocal("superEquip_master_add"), G_t10, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    
    local startY = addBgHeight - 45

    local keyToTitle = superEquipVoApi:getSEMasterAttributeType()
    local len = SizeOfTable(keyToTitle)
    local hang = math.ceil(len/2)
    local hangSpace = 30
    for i=1,hang do
      for j=1,2 do
        local index = (i - 1) * 2 + j
        if index <= len then
            local addType = keyToTitle[index]
            local typeLb=G_addWrapLb(addBg, ccp(32 + (j - 1) * (addBgWidth/2),startY -(i-1) * hangSpace), getlocal("superEquip_attUp_"..addType)..getlocal("armyUniform_maohao"), G_getLS(20,16), 120, {anchorCcp=ccp(0,1), childNum=3, fColor=G_subTitleColor})

            if i % 2 == 1 then
                G_addScale9Sp(addBg, ccp(G_getW(addBg)/2,G_getPy(typeLb)-G_getH(typeLb)/2), "seMaster_new_attBg.png", CCRect(14, 14, 2, 2), CCSizeMake(620, hangSpace), {anchorCcp=ccp(0.5,0.5), childNum=1})
            end

            local showValue = masterVo:getAttValueByType(addType)
            local valueLb=G_addLb(addBg, ccp(G_getPx(typeLb)+G_getW(typeLb),G_getPy(typeLb)-G_getH(typeLb)/2), redEquipVoApi:getEffectValueStr(addType,showValue,nil,nil,4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3,})
            if showValue > 0 then
              valueLb:setColor(G_ColorEquipGreen)
            end
        end
      end
    end 
end

function superEquipMasterDialogNew:updateMasterDetail(masterIndex)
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
          self.showSkillList[masterIndex] = {}
          if skillTb then
            local skillLen = SizeOfTable(skillTb)
            for i=1,skillLen do
              local skillId = skillTb[i][1] --  显示装备的技能信息
              local skillLv = skillTb[i][2]
              local skillPos = skillTb[i][#skillTb[i]] -- 装备号位
              local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillId,skillLv),22)
              skillNameLb:setColor(G_subTitleColor)
              local skillDescLb = GetTTFLabelWrap(superEquipVoApi:getEquipSkillDesById(skillId,skillLv),G_getLS(20,16),CCSizeMake(skillBg:getContentSize().width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
              local tmp = {skillNameLb,skillDescLb}
              if superEquipVoApi:checkMasterSkillActived(skillPos,masterId) == false then
                local unActivedLb = GetTTFLabel(getlocal("ac_zjdz_lab5",{getlocal("not_effect")}),22)
                unActivedLb:setColor(G_ColorRedFlower)
                table.insert(tmp,unActivedLb)
              end
              table.insert(self.showSkillList[masterIndex],tmp)
            end
          end
          skillTv:reloadData()

            if G_isNull(self.noSkillLb[masterIndex]) == false then
                if self.showSkillList[masterIndex] and SizeOfTable(self.showSkillList[masterIndex]) > 0 then
                    self.noSkillLb[masterIndex]:setVisible(false)
                else
                    self.noSkillLb[masterIndex]:setVisible(true)
                end
            end
        end
      end
    end
end

function superEquipMasterDialogNew:gotoSetSuperEquip(masterId,posIndex,masterIndex)
  local isUnlock = superEquipVoApi:checkIfPosUnlock(masterId,posIndex)
  if isUnlock == false then
      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superEquipVoApi:getMasterPosUnlockPromptStrNew(posIndex),30)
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

function superEquipMasterDialogNew:gotoUnSetSuperEquip(masterId,posIndex,masterIndex)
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

function superEquipMasterDialogNew:update(masterIndex)
    self:updateMasterDetail(masterIndex)
    if self.parentDialog and self.parentDialog.updateList then
      self.parentDialog:updateList()
    end
end

function superEquipMasterDialogNew:getSEMasterActivateDesTb(activateId)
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


function superEquipMasterDialogNew:tick()
end

function superEquipMasterDialogNew:dispose()

    eventDispatcher:removeEventListener("seMaster.main.refresh",self.refreshListener)
 
    G_rj("public/defenceEnemy/acDE_tab2_botBg.jpg")
    G_rj("public/superEquip/seMaster_bg1.jpg")

    self.list = nil
    self.showMasterList = nil
    self.masterLayer = nil
    self.showSkillList = nil
    self=nil
end




