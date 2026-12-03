require "luascript/script/game/scene/gamedialog/allianceDialog/allianceEventDialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceHelpDialog"

allianceFunctionDialogNew=commonDialog:new()

function allianceFunctionDialogNew:new(layerNum,parentDlg)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.parentDialog = parentDlg
    self.cellHeight=160
    if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="in" then
      self.cellHeight =200
    end
    self.functionTb = nil
    
    self.btnTb=nil
    self.listener=nil

    spriteController:addPlist("public/bestMixer/bestMixerImage.plist")
    spriteController:addTexture("public/bestMixer/bestMixerImage.pvr.ccz")

    spriteController:addPlist("public/defenceEnemy/defenceEnemyImage.plist")
    spriteController:addTexture("public/defenceEnemy/defenceEnemyImage.pvr.ccz")

    return nc
end

function allianceFunctionDialogNew:initFunctionTb()
  local function callBack1()
      if base.ifAllianceShopOpen==0 then

        do
          return
        end
      end
      allianceShopVoApi:showShopDialog(self.layerNum+1)
  end 

  local function callBack2()
      require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
      local td=allianceSkillDialog:new(self.layerNum+1)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end 

  local function callBack3()
      require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
      local td=allianceFuDialog:new(self.layerNum+1)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end 

  local function callBack4()
      local td=allianceEventDialog:new(self.layerNum+1)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_scene_event_title"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end 
  
  

  local function callBack5()--退出军团
      local warType = allianceVoApi:checkIfInWar()
      if warType ~= nil then
          local warTypeStr = ""
          if warType == 1 then
              warTypeStr = getlocal("backstage27014")
          elseif warType == 2 then
              warTypeStr = getlocal("backstage27012")
          end
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),warTypeStr,30)
          do return end
      end

      if base.defenceEnemy == 1 then
         if defenceEnemyVoApi:checkCanExitOrDelete(1) == false then  -- 抵抗叛军抵抗期内
            do return end
         end
      end
      
      if base.localWarSwitch==1 then
          if localWarVoApi:canQuitAlliance(1)==false then
              do return end
          end
      end
      if base.serverWarLocalSwitch==1 then
          if serverWarLocalVoApi:canQuitAlliance(1)==false then
              do return end
          end
      end
      if allianceDomainVoApi:checkDomainWarStartAndSignUp()==true then
          smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_error_exit"),nil,self.layerNum+1)
          do return end
      end
      -- 军团海域如果有采集部队，则无法退出军团
      local attackList = attackTankSoltVoApi:getAllAttackTankSlots()
      if attackList then
          for k,v in pairs(attackList) do
              if v.type==9 then
                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_quit_collect"),30)
                  do return end
              end
          end
      end
      if tonumber(allianceVoApi:getSelfAlliance().role)==2 and SizeOfTable(allianceMemberVoApi:getMemberTab())>1 then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_wufatuichuTip"),30)
          do
              return
          end
      else
          local quitType = 0
          
          local function leaveAlliance()
              if allianceVoApi:isInAllianceWar() then
                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("inAllianceWar"),30)

                  do
                      return
                  end
              end

              if attackTankSoltVoApi:getAllAttackTankSlotsHelpNum()>0 then
                  smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("haveTroopsInHelp"),nil,self.layerNum+1)
                  do return end
              end
              if helpDefendVoApi:isHasArrive() then
                  smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage8034"),true,self.layerNum+1)
                  do return end
              end
              -- 军团海域坐标
              local adPosX,adPosY
              if base.allianceDomainSwitch==1 then
                  adPosX,adPosY= allianceDomainVoApi:getAreaPos()
              end
              local function leaveAllianceCallBack(fn,data)
                  if base:checkServerData(data)==true then
                      -- allianceVoApi:clearSelfAlliance()--清空自己军团信息
                      allianceVoApi:clear()
                      allianceMemberVoApi:clear()--清空成员列表
                      allianceApplicantVoApi:clear()--清空
                      playerVoApi:clearAllianceData()
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_tuichuTip"),30)

                      self:close()--关闭板子
                      self.parentDialog:close(true)
                      chatVoApi:sendUpdateMessage(5,{})
                      --socketHelper:chatServerLogout()
                      -- allianceVoApi:clearRankAndGoodList()--清空军团列表
                      worldScene:updateAllianceName()
                      -- 清理军团旗帜
                      if base.allianceFlagSwitch==1 then
                          allianceFlagVoApi:reset()
                      end
                      --helpDefendVoApi:clear()--清空协防
                      --工会活动刷新数据
                      activityVoApi:updateAc("fbReward")
                      activityVoApi:updateAc("allianceLevel")
                      activityVoApi:updateAc("allianceFight")

                      if quitType==1 and adPosX and adPosY then
                          worldScene:removeAllianceDomainRange(adPosX,adPosY)
                          -- 军团海域刷新
                          eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=adPosX,y=adPosY}})
                      end
                  end
              end
              socketHelper:allianceQuit(allianceVoApi:getSelfAlliance().aid,nil,leaveAllianceCallBack)
          end
          if tonumber(allianceVoApi:getSelfAlliance().role)==2 and SizeOfTable(allianceMemberVoApi:getMemberTab())==1 then
                allianceSmallDialog:showOKDialog(leaveAlliance,getlocal("alliance_tuanzhangtuichuSureOK"),self.layerNum+1)
          else
              quitType = 1 -- 军团成员退出
              allianceSmallDialog:showOKDialog(leaveAlliance,getlocal("alliance_tuichuok"),self.layerNum+1)
          end
      end
  end
  
  local function callBack6()
      local td = allianceHelpDialog:new(self.layerNum+1)
      local tbArr={getlocal("alliance_help_tab1"),getlocal("alliance_help_tab2"),getlocal("alliance_help_tab3")}
      local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0,0,400,350),CCRect(168,86,10,10),tbArr,nil,nil,getlocal("alliance_help"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

  local function callBack7()
        rebelVoApi:showMainDialog(self.layerNum+1)
  end


  local function showAllianceDomain()
      allianceDomainVoApi:showMainDialog(self.layerNum+1)
  end

  self.functionTb={
  {icon="Icon_novicePacks.png",nameKey="allianceShop",descKey="alliance_function_desc1",callBack=callBack1,index=2},
  {icon="Icon_ke_yan_zhong_xin.png",nameKey="alliance_technology",descKey="alliance_function_desc2",callBack=callBack2,index=3},
  {icon="mainBtnCheckpoint_Down.png",nameKey="alliance_duplicate",descKey="alliance_function_desc3",callBack=callBack3,index=4},
  }
  
  if base.allianceDomainSwitch==1 then
      local hData={icon="allianceDomainIcon.png",nameKey="allianceDomain_main",descKey="allianceDomain_main_desc",callBack=showAllianceDomain,index=0}
      table.insert(self.functionTb,hData)
  end

  if base.allianceHelpSwitch==1 then
      local hData={icon="alliance_tip1.png",nameKey="alliance_help",descKey="alliance_function_desc6",callBack=callBack6,index=7}
      table.insert(self.functionTb,hData)
  end

  if base.isRebelOpen==1 then
    local iconName="rebelPic.png"
    if G_getBHVersion()==2 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
        iconName = "rebelPic_banhao.png"
    end

      local rebData={icon=iconName,nameKey="alliance_rebel_detail",descKey="alliance_function_desc7",callBack=callBack7,index=5}
      table.insert(self.functionTb,rebData)
  end

  local warData = {icon="Icon_warn.png",nameKey="alliance_scene_event_title",descKey="alliance_function_desc4",callBack=callBack4,index=6}
  local allianceQuitData = {icon="newAlliance_quit.png",nameKey="alliance_scene_quit_alliance_title",descKey="alliance_quitDes",callBack=callBack5,index=8, btnStr = getlocal("alliance_scene_quit_alliance_title")}
  table.insert(self.functionTb,warData)
  table.insert(self.functionTb,allianceQuitData)

  if base.isAllianceSkillSwitch==0 then
     for k,v in pairs(self.functionTb) do
      if v.nameKey=="alliance_technology" then
          table.remove(self.functionTb,k)
      end
    end
  end

  if base.ifAllianceShopOpen==0 then
    for k,v in pairs(self.functionTb) do
      if v.nameKey=="allianceShop" then
          table.remove(self.functionTb,k)
      end
    end
  end
  if base.isAllianceFubenSwitch==0 then
    for k,v in pairs(self.functionTb) do
      if v.nameKey=="alliance_duplicate" then
          table.remove(self.functionTb,k)
      end
    end
  end
  
    if base.bestMixerSwitch==1 then
        local function showBestMixer()
            bestMixerVoApi:showEnterDialog(self.layerNum+1)
        end
        local hData={icon="bm_main_icon.png",iconbg="blueBg.png",nameKey="bestMixer_name",descKey="bestMixer_desc",callBack=showBestMixer,index=1}
        table.insert(self.functionTb,hData)
    end

    if base.fireLandSwitch==1 then
        local function showAllianceGather()
            fireLandVoApi:showAllianceGatherListDialog(self.layerNum+1)
        end
        local hData={icon="allianceGather_icon.png",nameKey="fireLand_aGather",descKey="fireLand_aGather_desc",callBack=showAllianceGather,index=2}
        table.insert(self.functionTb,hData)
    end

    -- 抵抗叛军
    if base.defenceEnemy == 1 then
        local function showDefenceEnemyDialog()
            -- 跨期清一下部队的数据
            local openTimes = defenceEnemyVoApi:getOpenTimes()
            if defenceEnemyVoApi:getHasOpenTimes() ~= openTimes then
                defenceEnemyVoApi:clear()
            end

            defenceEnemyVoApi:showDefenceEnemyMainDialog(self.layerNum+1)
        end
        local hData={icon="acDE_icon_enemyType_3.png",iconbg="acDE_bg_enemyType_3.png",nameKey="rebelReactor_title",descKey="rebelReactor_desc",callBack=showDefenceEnemyDialog,index=-1}
        table.insert(self.functionTb,hData)
    end

    local function sortList(a,b)
        if a.index<b.index then
            return true
        end
        return false
    end
    table.sort(self.functionTb,sortList)
    self.btnTb={}
end

--设置对话框里的tableView
function allianceFunctionDialogNew:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,G_VisibleSizeHeight - 110))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(20,20))
    self:initFunctionTb()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-130),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)

    local function numTipRefresh(event,data)
        if self and self.btnTb and data then
          local key=data.key
          if self.btnTb[key] and self.refreshNumTips then
            self:refreshNumTips(key)
          end
        end
    end
    self.listener=numTipRefresh
    eventDispatcher:addEventListener("allianceFunction.numChanged",numTipRefresh)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceFunctionDialogNew:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.functionTb)
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       tmpSize=CCSizeMake(400,self.cellHeight)
         
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96),function()end)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.cellHeight-6))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       cell:addChild(backSprie,1)

       
      local mIcon=nil
       if self.functionTb[idx+1].icon=="mainBtnCheckpoint_Down.png" or self.functionTb[idx+1].icon=="alliance_tip1.png" then
         mIcon=CCSprite:createWithSpriteFrameName("Icon_BG.png")
         mIcon:setAnchorPoint(ccp(0,0.5))
         mIcon:setScale(100/78)
         mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
         backSprie:addChild(mIcon,1)

         local mIcon2=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
         mIcon2:setScale(78/100)
         --mIcon:setAnchorPoint(ccp(0,0.5))
         mIcon2:setPosition(ccp(mIcon:getContentSize().width/2,mIcon:getContentSize().height/2))
         mIcon:addChild(mIcon2,2)
       else
         mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
         mIcon:setAnchorPoint(ccp(0,0.5))
         mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
         backSprie:addChild(mIcon,2)
       end

        if self.functionTb[idx+1].iconbg then
            local iconBgSp=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].iconbg)
            iconBgSp:setPosition(mIcon:getPositionX()+mIcon:getContentSize().width/2,mIcon:getPositionY())
            backSprie:addChild(iconBgSp)
        end

       local fontSize = 28
       local fontWidth = 250
       if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
          fontSize = 22
          fontWidth = 280
       end

        local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),G_t4,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        qualityLb:setAnchorPoint(ccp(0,1))
        qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width*mIcon:getScale()+15,backSprie:getContentSize().height-30))

        -- qualityLb:setColor(G_ColorGreen2)
        if self.functionTb[idx+1].nameKey == "rebelReactor_title" then
            local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage() -- 活动开启时间段

            if base.serverTime >= openSt and base.serverTime <= openEt then
                qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey).." ("..getlocal("ac_germancard_lb10")..")",G_t4,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                qualityLb:setAnchorPoint(ccp(0,1))
                qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width*mIcon:getScale()+15,backSprie:getContentSize().height-30))
            elseif defenceEnemyVoApi:checkInAcWeek() == false then -- 不在活动周
                local str = getlocal(self.functionTb[idx+1].nameKey).." ("..getlocal("warStatue_willOpen")..")"
                if G_getCurChoseLanguage()=="ru" then
                    str = getlocal(self.functionTb[idx+1].nameKey)
                end
                qualityLb=GetTTFLabelWrap(str,G_t4,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                qualityLb:setAnchorPoint(ccp(0,1))
                qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width*mIcon:getScale()+15,backSprie:getContentSize().height-30))
            end
        end
        backSprie:addChild(qualityLb)


       
       local descLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].descKey),G_t6,CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       descLb:setAnchorPoint(ccp(0,1))
       descLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width*mIcon:getScale()+15,backSprie:getContentSize().height-70))
       backSprie:addChild(descLb)

        if self.functionTb[idx+1].nameKey == "rebelReactor_title" then
            local descStr, lbColor = defenceEnemyVoApi:getAcDesc()
            descLb:setString(descStr)
            descLb:setColor(lbColor)
            descLb:setPositionY(backSprie:getContentSize().height-85)
        end  



       local function onSelectAll()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self.functionTb[idx+1].callBack()
            end
       end
       local btnStr = self.functionTb[idx+1].btnStr or getlocal("allianceWar_enter")
       local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,btnStr,25)
       selectAllItem:setAnchorPoint(ccp(1,0.5))
       local selectAllBtn=CCMenu:createWithItem(selectAllItem);
       selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
       selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
       backSprie:addChild(selectAllBtn)
       
       local key=self.functionTb[idx+1].nameKey
       self.btnTb[key]=selectAllItem

       G_addNumTip(selectAllItem,ccp(selectAllItem:getContentSize().width+5,selectAllItem:getContentSize().height-15))

       self:refreshNumTips(key)
       
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end


--用户处理特殊需求,没有可以不写此方法
function allianceFunctionDialogNew:doUserHandler()

end

function allianceFunctionDialogNew:tick()

end

function allianceFunctionDialogNew:refreshNumTips(nameKey)
    local function refreshTip(key)
        local count=0
        if key=="alliance_duplicate" then --军团副本
            local rewardCount,availableCount=allianceFubenVoApi:getFunbenRewards()
            count=availableCount
        elseif key=="alliance_scene_event_title" then --军团事件
            count=allianceVoApi:getUnReadEventNum()
        elseif key=="alliance_help" then --军团协助
            local helplist=allianceHelpVoApi:getList(1)
            if helplist then
                count=SizeOfTable(helplist)
            end
        elseif key=="alliance_rebel_detail" then --叛军详情
            local rebellist=rebelVoApi:getRebelList(1)
            if rebellist then
                count=SizeOfTable(rebellist)
            end
        end
        if self == nil or self.bgLayer == nil then
          do return end
        end
        if count>0 then
            G_refreshNumTip(self.btnTb[key],true,count)
        else
            G_refreshNumTip(self.btnTb[key],false)
        end
    end
    if nameKey then
        refreshTip(nameKey)
    else
        if self.btnTb then
            for k,v in pairs(self.btnTb) do
                refreshTip(k)
            end
        end
    end
end

function allianceFunctionDialogNew:dispose()
    eventDispatcher:removeEventListener("allianceFunction.numChanged",self.listener)
    self.functionTb = nil
    self.cellHeight = nil
    self.btnTb=nil
    self.listener=nil
    self.bgLayer = nil
    self=nil

    spriteController:removePlist("public/bestMixer/bestMixerImage.plist")
    spriteController:removeTexture("public/bestMixer/bestMixerImage.pvr.ccz")

    spriteController:removePlist("public/defenceEnemy/defenceEnemyImage.plist")
    spriteController:removeTexture("public/defenceEnemy/defenceEnemyImage.pvr.ccz")
end




