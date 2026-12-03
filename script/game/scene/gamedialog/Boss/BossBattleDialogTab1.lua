BossBattleDialogTab1={}

function BossBattleDialogTab1:new( ... )
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parent=nil
    self.selectMyselfAttack=nil
    self.bossHp=nil
    self.destoryPaotou={}
    self.bossState=nil

    self.tankFireTb = nil

    self.checkBook = false 

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
    require "luascript/script/config/gameconfig/bossCfg"
    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage2.plist")
    return nc
end

function BossBattleDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bossHp=BossBattleVoApi:getBossNowHp()
    self.selectMyselfAttack=BossBattleVoApi:getAttackSelf()
    self.bossState=BossBattleVoApi:getBossState()
    self:initTableView()
    return self.bgLayer
end

function BossBattleDialogTab1:initTableView()
    self.cellH=G_SH-120
	  local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, self.cellH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv,5)
    self.tv:setMaxDisToBottomOrTop(0)

    G_addSp(self.bgLayer, ccp(0,G_SH-80), "bossBattle_ship.jpg", {anchorCcp=ccp(0,1), childNum=1})
    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function BossBattleDialogTab1:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return 1
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize =CCSizeMake(G_SW, self.cellH)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
      local cell=CCTableViewCell:new()
      cell:autorelease()

      local mainBgH = cellH
      self.BossMainSP = G_addScale9Sp(cell, ccp(0,self.cellH), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW,self.cellH), {anchorCcp=ccp(0,1), childNum=10, opacity=0} )
      G_addInfoBtn(cell, self.layerNum, ccp(G_SW-35, self.cellH-60), 5, "BossBattle_tip")
      -- time
      self.CDTime = G_addWrapLb(cell, ccp(G_SW*0.5, self.cellH-50), getlocal("acCD"), 20, 580, {anchorCcp=ccp(0.5, 0.5),lbType="center", fColor=G_ColorYellowPro})

      -- boss info
      local gType = BossBattleVoApi:getBossGround()
      local function showGroundDetail()
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if newGuidMgr:isNewGuiding()==true then
                  do return end
              end
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              PlayEffect(audioCfg.mouseClick)
              worldBaseVoApi:showGroundTypeDetail(self.layerNum+1,gType)
          end
      end
      local bossInfoBkg = G_addSp(cell, ccp(0,self.cellH-80), "bossBattle_descBkg.png", {anchorCcp=ccp(0,1), childNum=1})
      local bossBkgH = G_getH(bossInfoBkg)
      G_addSp(bossInfoBkg, ccp(20, bossBkgH*0.5), "bossBattle_shipIcon.png", {anchorCcp=ccp(0,0.5), childNum=1})
      G_addSp(bossInfoBkg, ccp(110, bossBkgH*0.7), "world_ground_"..(gType or 0)..".png", {anchorCcp=ccp(0,0.5), scale=0.8, childNum=1, layerNum=self.layerNum, touchNum=3, callFun=showGroundDetail})
      G_addLb(bossInfoBkg, ccp(166, bossBkgH*0.72), getlocal("BossBattle_name")..getlocal("buffLv",{BossBattleVoApi:getBossLv()}), 20, {anchorCcp=ccp(0, 0.5)})

      self.myDamageLb = G_addLb(bossInfoBkg, ccp(20, -10), getlocal("BossBattle_myDamage",{FormatNumber(BossBattleVoApi:getMyselfPoint())}), 20, {anchorCcp=ccp(0, 1), fColor=G_ColorYellow})

      local paotouNum = tonumber(BossBattleVoApi:getBossNowHp())/tonumber(BossBattleVoApi:getBossMaxHp())*6
      AddProgramTimer(bossInfoBkg,ccp(300,20),111,12,"","bossBattle_proBkg.png","bossBattle_pro.png",131)
      local per = (paotouNum - math.floor(paotouNum)) * 100
      if tonumber(BossBattleVoApi:getBossNowHp())>0 and per==0 then
        per =100
      end
      self.timerSpriteLv = bossInfoBkg:getChildByTag(111)
      self.timerSpriteLv=tolua.cast(self.timerSpriteLv,"CCProgressTimer")
      self.timerSpriteLv:setPercentage(per)

      self.perLb = tolua.cast(self.timerSpriteLv:getChildByTag(12),"CCLabelTTF")
      self.perLb:setString(getlocal("scheduleChapter",{FormatNumber(BossBattleVoApi:getBossNowHp()),FormatNumber(BossBattleVoApi:getBossMaxHp())}))
      self.timerSpritebg = bossInfoBkg:getChildByTag(131)
      self.timerSpritebg:setVisible(true)

      local xSp = G_addSp(bossInfoBkg,ccp(530, 30),"bossBattle_numX.png",{anchorCcp=ccp(0.5,0.5), scale=1.2})
      self.bossPaotouLb = G_addSp(xSp,ccp(35, G_getH(xSp)*0.5),"bossBattle_num"..math.ceil(paotouNum)..".png",{anchorCcp=ccp(0,0.5)})

      -- mask state
      self.iconMask = G_addSp(cell, ccp(G_SW*0.5, self.cellH-260), "bossBattle_start.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
      self.maskLb = G_addWrapLb(self.iconMask, ccp(G_getW(self.iconMask)*0.5, G_getH(self.iconMask)*0.5-10), "", 22, 580, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorYellow})
       self.liveLb = G_addWrapLb(self.iconMask, ccp(G_getW(self.iconMask)*0.5, G_getH(self.iconMask)*0.5-5), "", 20, 580, {anchorCcp=ccp(0.5, 0.5),lbType="center", fColor=G_ColorRed})

      if base.worldBossReserve==1 then
        -- 预设阶段
         self.bookContentBg = G_addScale9Sp(cell, ccp(0,self.cellH-420), "BlackAlphaBg.png", CCRect(1,1,1,1), CCSizeMake(G_SW,100), {anchorCcp=ccp(0,0.5), childNum=1, opacity=0} )
         local bookCheckSp = G_addSp(self.bookContentBg, ccp(180,G_getH(self.bookContentBg)*0.5), "bossBattle_gou.png", {anchorCcp=ccp(0,0.5), childNum=3})
         local bookCheckLb = G_addWrapLb(self.bookContentBg, ccp(G_getPx(bookCheckSp)+40, G_getPy(bookCheckSp)), getlocal("worldBoss_book_desc",{bossCfg.autoRBTime}), 20, 360, {anchorCcp=ccp(0, 0.5),lbType="left"})
        bookCheckSp:setVisible(BossBattleVoApi:getBookStatus())

          local function touchBook()
              if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  if G_checkClickEnable()==false then
                      do return end
                  else
                      base.setWaitTime=G_getCurDeviceMillTime()
                  end
                  PlayEffect(audioCfg.mouseClick)
                  if playerVoApi:getVipLevel()>=bossCfg.vipLimit or playerVoApi:getPlayerLevel()>=bossCfg.altLevel then
                  else
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldBoss_book_condition",{bossCfg.vipLimit,bossCfg.altLevel}),28)
                      do return end
                  end
                  if self:checkNoTroops()==false then
                      do return end
                  end
                  if BossBattleVoApi:getBossState()~=2 then
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldBoss_book_state_error"),28)
                      do return end
                  end
                  local function bookCallBack(bookState)
                      bookFlag = bookState
                      if bookCheckSp then
                          bookCheckSp:setVisible(bookFlag)
                      end
                  end
                  local flag = true
                  if bookFlag==true then
                      flag = false
                  end
                  BossBattleVoApi:requestBossBook(bookCallBack,flag)
              end
          end
          local bookItem = GetButtonItem("bossBattle_gouBkg.png","bossBattle_gouBkg.png","bossBattle_gouBkg.png",touchBook,5,nil)
          bookItem:setAnchorPoint(ccp(0,0.5))
          local bootMenu=CCMenu:createWithItem(bookItem)
          bootMenu:setTouchPriority(-(self.layerNum-1)*20-4)
          bootMenu:setPosition(G_getPx(bookCheckSp), G_getPy(bookCheckSp))
          self.bookContentBg:addChild(bootMenu,1)
      end

      -- 战斗阶段
      self.battleContentBg = G_addScale9Sp(cell, ccp(0,self.cellH-420), "BlackAlphaBg.png", CCRect(1,1,1,1), CCSizeMake(G_SW,100), {anchorCcp=ccp(0,0.5), childNum=1, opacity=0} )
      self.attackMyselfSp = G_addSp(self.battleContentBg, ccp(240,G_getH(self.battleContentBg)*0.5), "bossBattle_gou.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
      local attackMySelf = G_addWrapLb(self.battleContentBg, ccp(G_getPx(self.attackMyselfSp)+40, G_getPy(self.attackMyselfSp)), getlocal("BossBattle_MyselfAttack"), 20, 360, {anchorCcp=ccp(0, 0.5),lbType="left"})
      if self.selectMyselfAttack==0 then
          self.attackMyselfSp:setVisible(false)
      end

      local function touch( ... )
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          if newGuidMgr:isNewGuiding()==true then
              do return end
          end
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          if playerVoApi:getVipLevel()<bossCfg.vipLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_VipLimit",{bossCfg.vipLimit}),28)
            do return end
          end
          if self:checkNoTroops()==false then
            do return end
          end
          if BossBattleVoApi:getBossState()~=3 then
              do return end
          end
          if self.selectMyselfAttack == 1 then
             self.selectMyselfAttack = 0
             --self.attackMyselfSp:setVisible(false)
          else
              self.selectMyselfAttack = 1
              --self.attackMyselfSp:setVisible(true)
          end

          local hTb=nil
          if heroVoApi:isHaveTroops() then
              hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(12))
          end
          local equipId = superEquipVoApi:getBattleEquip(12)
          local at=AITroopsFleetVoApi:getAITroopsByType(12)
          local function callback(fn,data)
              local ret,sData = base:checkServerData(data)
              if ret==true then
                heroVoApi:setBossHeroList(hTb)
                if sData.data.worldboss then
                    BossBattleVoApi:onRefreshData(sData.data.worldboss)
                end
                if self.selectMyselfAttack == 0 then
                   --self.selectMyselfAttack = 0
                   self.attackMyselfSp:setVisible(false)
                else
                    --self.selectMyselfAttack = 1
                    local zoneId=tostring(base.curZoneID)
                    local gameUid=tostring(playerVoApi:getUid())
                    local key = G_local_BossAttackSelf..zoneId..gameUid
                    local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(key)
                    print("settingsValue......",key,settingsValue)
                    if settingsValue==nil or settingsValue=="" then
                        -- require "luascript/script/game/scene/gamedialog/Boss/BossBattleMyselfAttack"
                        -- BossBattleMyselfAttack:create(self.layerNum+1)
                        local zoneId=tostring(base.curZoneID)
                        local gameUid=tostring(playerVoApi:getUid())
                        local key = G_local_BossAttackSelf..zoneId..gameUid
                        CCUserDefault:sharedUserDefault():setStringForKey(key,"true")
                        CCUserDefault:sharedUserDefault():flush()
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,getlocal("dialog_title_prompt"),getlocal("BossBattle_MyselfAttack_desc"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"))
            
                    end
                    self.attackMyselfSp:setVisible(true)
                end
              end
          end
          local equipId2 = superEquipVoApi:getMasterStrForBattle(equipId)
          if equipId2 ~= -1 then
            socketHelper:BossBattleSettroops(tankVoApi:getTanksTbByType(12),callback,hTb,self.selectMyselfAttack,equipId2,nil,nil,at)
          end
        end
        
      end
      local AttackSelfbgSp = GetButtonItem("bossBattle_gouBkg.png","bossBattle_gouBkg.png","bossBattle_gouBkg.png",touch,5,nil)
      AttackSelfbgSp:setAnchorPoint(ccp(0.5,0.5))
      self.attackSelfBtn=CCMenu:createWithItem(AttackSelfbgSp)
      self.attackSelfBtn:setTouchPriority(-(self.layerNum-1)*20-4)
      self.attackSelfBtn:setPosition(G_getPx(self.attackMyselfSp), G_getPy(self.attackMyselfSp))
      self.battleContentBg:addChild(self.attackSelfBtn)

      
      G_addWrapLb(cell, ccp(G_SW*0.5, self.cellH-380), getlocal("BossBattle_tankContent"), G_getLS(22,18), 580, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorBlue})

      --攻击按钮

      local function clickHandler()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          if newGuidMgr:isNewGuiding()==true then
              do return end
          end
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          if self:checkNoTroops()==false then
            do return end
          end
          local isLive = 0
          if BossBattleVoApi:getAttackTime() and BossBattleVoApi:getAttackTime()>0 and (base.serverTime-BossBattleVoApi:getAttackTime())<=bossCfg.reBornTime then
            isLive = 1
          end
          local function attakcCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
              if BossBattleVoApi:getAttackTime() and BossBattleVoApi:getAttackTime()>0 and (base.serverTime-BossBattleVoApi:getAttackTime())<=bossCfg.reBornTime then
                playerVoApi:setGems(playerVoApi:getGems() - bossCfg.reBorn)
              end
              if sData.data.worldboss then
                self:attakcCallback(sData.data.worldboss)
              end
              if sData.data.report then--测试用,世界Boss战斗
                -- local attackData={data=sData.data,isAttacker=true,isReport=false,destoryPaotou=self.destoryPaotou}
                local attackData={data=sData.data,destoryPaotou=self.destoryPaotou}
                -- BossBattleScene:initData(attackData)
                BossBattleSceneNew:initData(attackData)
              end
              
             -- activityAndNoteDialog:closeAllDialog()
            end
          end
          if isLive == 1 then
            if playerVoApi:getGems()<bossCfg.reBorn then
                local function closeHandler( ... )
                  require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
                  activityAndNoteDialog:closeAllDialog()
                end
                GemsNotEnoughDialog(nil,nil,bossCfg.reBorn - playerVoApi:getGems(),self.layerNum+1,bossCfg.reBorn,closeHandler)            
                do return end
            end
            local function onConfirm( ... )
             socketHelper:BossBattleAttack(isLive,attakcCallback)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("BossBattle_toLiveConfirm",{bossCfg.reBorn}),nil,self.layerNum+1)
          else
            socketHelper:BossBattleAttack(isLive,attakcCallback)
          end
        end
      end

      -- self.btnItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",clickHandler,nil,getlocal("tankAtk"),25,111)
      self.btnItem = GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",clickHandler,nil,getlocal("tankAtk"),25,111)
      local menu=CCMenu:createWithItem(self.btnItem);
      menu:setTouchPriority(-(self.layerNum-1)*20-3);
      menu:setPosition(G_SW*0.5,0)
      self.battleContentBg:addChild(menu)

      if base.worldBossReserve==1 then
          -- 预设阶段
          if BossBattleVoApi:getBossState()==2 then
              if self.bookContentBg then
                  self.bookContentBg:setVisible(true)
                  self.bookContentBg:setPositionX(0)
              end

              if self.battleContentBg then
                  self.battleContentBg:setVisible(false)
                  self.battleContentBg:setPositionX(9999)
              end
          else
              if self.bookContentBg then
                  self.bookContentBg:setVisible(false)
                  self.bookContentBg:setPositionX(9999)
              end

              if self.battleContentBg then
                  self.battleContentBg:setVisible(true)
                  self.battleContentBg:setPositionX(0)
              end
          end
      end
      
      local titleBkg = G_addSp(cell, ccp(G_SW*0.5, self.cellH-520), "bossBattle_titleBkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
      G_addLb(titleBkg, G_getC(titleBkg), getlocal("BossBattle_buffTitle"), G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5)})


      local buffCfg = bossCfg.buffSkill
      local len = SizeOfTable(buffCfg)
      for i=1,len do
        local buffId = "b"..i
        local bid = buffId
        local buffData = buffCfg[buffId]
        local posX = i*158
        local posY = self.cellH-500
        local function buyBuff(object,name,tag)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if newGuidMgr:isNewGuiding()==true then
                do return end
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function updateCallback( ... )
              if self.tv then
                self.tv:reloadData()
              end
            end
            require "luascript/script/game/scene/gamedialog/Boss/BossBuyBuffDialog"
            BossBuyBuffDialog:createWithBuffId(i,self.layerNum+1,updateCallback)
          end
          
        end
        local buffLv=tonumber(BossBattleVoApi:getBattlefieldUser()[buffId])
        local per=tonumber(bossCfg.buffSkill[buffId]["probability"][buffLv+1])
        local titleBkg = G_addSp(cell, ccp(i*158, G_getPy(titleBkg)-G_getH(titleBkg)-5), "bossBattle_zjBkg.png", {anchorCcp=ccp(1,1), childNum=1})
        local tw = G_getW(titleBkg)
        local th = G_getH(titleBkg)
        local iconSp = G_addSp(titleBkg, ccp(tw*0.5, th-15),"bossBattle_zj"..i..".png", {anchorCcp=ccp(0.5,1), childNum=1})
        local lvBkg = G_addSp(iconSp, ccp(G_getW(iconSp), 0), "bossBattle_zjLvBkg.png", {anchorCcp=ccp(1,0)})
        G_addLb(lvBkg, ccp(G_getW(lvBkg)-2, G_getH(lvBkg)*0.5), G_LV()..buffLv, 20, {anchorCcp=ccp(1, 0.5)})
        local nameLb = G_addWrapLb(titleBkg, ccp(10, th-128), getlocal(buffData.name), G_getLS(20,18), 130, {anchorCcp=ccp(0, 0.5), lbType="center"})
        local addLb = G_addWrapLb(titleBkg, ccp(10, th-156), getlocal("bossBattle_skill_desc",{buffData["per"]*100}), G_getLS(20,18), 130, {anchorCcp=ccp(0, 0.5), lbType="center"})

        if tonumber(BossBattleVoApi:getBattlefieldUser()[bid])==bossCfg.buffSkill[bid]["maxLv"] then
            G_addWrapLb(titleBkg, ccp(10, 50), getlocal("alliance_lvmax"), G_getLS(20,18), 130, {anchorCcp=ccp(0, 0.5), lbType="center"})
        else
            G_addWrapLb(titleBkg, ccp(10, th-188), getlocal("tip_succeedRate",{per}), G_getLS(20,18), 140, {anchorCcp=ccp(0, 0.5), lbType="center", fColor=G_ColorGreen})
            local costTb = FormatItem(bossCfg.buffSkill[buffId].cost)
            local costItem = costTb[1]
            G_addSp(titleBkg, ccp(65, th-220), costItem.pic, {anchorCcp=ccp(1,0.5), scale=0.3})
            G_addLb(titleBkg, ccp(70, th-220), FormatNumber(costItem.num), 20, {anchorCcp=ccp(0, 0.5)})

            local function clickHandler()
                if tonumber(BossBattleVoApi:getBattlefieldUser()[bid])==bossCfg.buffSkill[bid]["maxLv"] then
                    local str=getlocal("technology_max_level",{getlocal(bossCfg.buffSkill[bid].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
                    do return end
                  end

                  if costItem.key=="gem" or costItem.key=="gems" then
                          if playerVoApi:getGems()<tonumber(costItem.num) then
                            local function jumpGemDlg()
                                vipVoApi:showRechargeDialog(self.layerNum+2)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)

                            do return end
                          end
                    elseif playerVo[costItem.key] then
                        if playerVo[costItem.key]<tonumber(costItem.num) then
                           smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+1)
                          do return end
                        end
                    end

                  


                  local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                          if ret==true then

                            BossBattleVoApi:setHadBuyBuff(sData.data.worldboss.info.b)
                            local str=getlocal("buffSuccess")
                            if buffLv==oldLv then
                              str=getlocal("buffField")

                            else
                              oldLv=buffLv
                            end
                            playerVoApi:setValue(costItem.key,playerVo[costItem.key]-tonumber(costItem.num))
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
                            self:refresh()
                            if self.tv then
                              self.tv:reloadData()
                            end
                          end
                  end
                  socketHelper:BossBattleBuyBuff(bid,callback)
            end

            local btnItem = GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",clickHandler,nil,getlocal("activation"),22,111)
            local menu=CCMenu:createWithItem(btnItem);
            menu:setScale(0.8)
            menu:setAnchorPoint(ccp(0.5, 0))
            menu:setTouchPriority(-(self.layerNum-1)*20-3);
            menu:setPosition(10, 20)
            titleBkg:addChild(menu)

            local state = BossBattleVoApi:getBossState()
            menu:setEnabled(state==3 or state==2)
        end
      end
      self:refresh()
      return cell
   elseif fn=="ccTouchBegan" then
      self.isMoved=false
      return true
   elseif fn=="ccTouchMoved" then
      self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function BossBattleDialogTab1:checkNoTroops()
  local isEableAttack=true
  local num=0;
  for k,v in pairs(BossBattleVoApi:getBossTroops()) do
      if SizeOfTable(v)==0 then
          num=num+1;
      end
  end
  if num==6 or SizeOfTable(BossBattleVoApi:getBossTroops())==0 then
      isEableAttack=false
  end
  if isEableAttack==false then
      self:updateSelect()
      smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_noTroops"),nil,self.layerNum+1,nil)
  end
  return isEableAttack
end

function BossBattleDialogTab1:updateSelect()
  if self.selectMyselfAttack == 1 then
    self.selectMyselfAttack = 0 
  end
end

function BossBattleDialogTab1:refresh()
  local bossState,leftTime = BossBattleVoApi:getBossState()
  
  if base.worldBossReserve==1 then
          -- 预设阶段
          if bossState==2 then
              if self.bookContentBg then
                  self.bookContentBg:setVisible(true)
                  self.bookContentBg:setPositionX(0)
              end

              if self.battleContentBg then
                  self.battleContentBg:setVisible(false)
                  self.battleContentBg:setPositionX(9999)
              end
          else
              if self.bookContentBg then
                  self.bookContentBg:setVisible(false)
                  self.bookContentBg:setPositionX(9999)
              end

              if self.battleContentBg then
                  self.battleContentBg:setVisible(true)
                  self.battleContentBg:setPositionX(0)
              end
          end
      end
  if bossState==3 then  --boss战进行中
    if self.bossState ~= bossState then
      local function onRequestEnd(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret==true then
              self.bossState=bossState
              if sData and sData.data and sData.data.worldboss then
                  BossBattleVoApi:onRefreshData(sData.data.worldboss)
                  if self and self.tv then
                    self.tv:reloadData()
                    do return end
                  end
              end
          end
      end
      socketHelper:BossBattleInfo(onRequestEnd)
    end
    if self.BossMainSP then
      local bossNowHp = BossBattleVoApi:getBossNowHp()
      if bossNowHp<self.bossHp then
        local damage = self.bossHp-bossNowHp
        self.bossHp = bossNowHp
        self.subLifeLb=GetBMLabel(-damage,G_FontSrc,20)
        self.subLifeLb:setAnchorPoint(ccp(0.5,0.5))
        self.subLifeLb:setPosition(260,self.cellH-300)
        self.BossMainSP:addChild(self.subLifeLb)

        local function subMvEnd()
          if self.subLifeLb then
            self.subLifeLb:removeFromParentAndCleanup(true)
            self.subLifeLb=nil
          end
        end
        local subMvTo=CCMoveTo:create(0.2,ccp(260,self.cellH-300))
        local delayTime=CCDelayTime:create(0.3)
        local subMvTo2=CCMoveTo:create(0.4,ccp(260,self.cellH-200))
        local  subfunc=CCCallFuncN:create(subMvEnd);
        local fadeOut=CCFadeTo:create(0.4,0)
        local fadeArr=CCArray:create()
        fadeArr:addObject(subMvTo2)
        fadeArr:addObject(fadeOut)
        local spawn=CCSpawn:create(fadeArr)
        local acArr=CCArray:create()
        acArr:addObject(subMvTo)
        local wzScaleTo=CCScaleTo:create(0.2,1.5)
        local wzScaleBack=CCScaleTo:create(0.2,1.1)
        acArr:addObject(wzScaleTo)
        acArr:addObject(wzScaleBack)
        acArr:addObject(delayTime)
        acArr:addObject(spawn)
        acArr:addObject(subfunc)
        local  subseq=CCSequence:create(acArr)
        self.subLifeLb:runAction(subseq)
        

      end
    end
    if self.maskLb then
        self.maskLb:setVisible(false)
    end
    if self.iconMask then
      self.iconMask:setVisible(false)
    end

    if self.timerSpriteLv and self.timerSpritebg then
      self.timerSpriteLv:setVisible(true)
      self.timerSpritebg:setVisible(true)

      local paotouNum = tonumber(BossBattleVoApi:getBossNowHp())/tonumber(BossBattleVoApi:getBossMaxHp())*6
      local per = (paotouNum - math.floor(paotouNum)) * 100
      if tonumber(BossBattleVoApi:getBossNowHp())>0 and per==0 then
        per =100
      end
      -- local per = tonumber(BossBattleVoApi:getBossNowHp())/tonumber(BossBattleVoApi:getBossMaxHp()) * 100
      self.timerSpriteLv:setPercentage(per)

      self.perLb:setString(getlocal("scheduleChapter",{FormatNumber(BossBattleVoApi:getBossNowHp()),FormatNumber(BossBattleVoApi:getBossMaxHp())}))
       if self.bossPaotouLb then
        self.bossPaotouLb:setVisible(true)
        if self.bossPaotouLb:getParent() then
          self.bossPaotouLb:getParent():setVisible(true)
        end
      end
      G_changeSprite(self.bossPaotouLb, "bossBattle_num"..math.ceil(paotouNum)..".png")
    end
    if self.CDTime then
      self.CDTime:setString(getlocal("BossBattle_bossEndTime",{G_getTimeStr(leftTime)}))
    end
    if self.btnItem then
      self.btnItem:setVisible(true)
    end
    if BossBattleVoApi:getAttackTime() and BossBattleVoApi:getAttackTime()>0 and (base.serverTime-BossBattleVoApi:getAttackTime())<=bossCfg.reBornTime then
      if self.liveLb then
        self.liveLb:setVisible(true)
        if self.iconMask then
          self.iconMask:setVisible(true)
        end
        local btnLb = tolua.cast(self.btnItem:getChildByTag(111),"CCLabelTTF")
        btnLb:setString(getlocal("BossBattle_toLiveBtn"))
        self.liveLb:setString(getlocal("BossBattle_toLive",{G_getTimeStr(bossCfg.reBornTime-(base.serverTime-BossBattleVoApi:getAttackTime()))}))
      end
    else

      if self.liveLb then
        self.liveLb:setVisible(false)
        local btnLb = tolua.cast(self.btnItem:getChildByTag(111),"CCLabelTTF")
        btnLb:setString(getlocal("tankAtk"))
      end
      if self.selectMyselfAttack == 1 then
        self:checkNoTroops()
        local function attakcCallback(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret==true then
            if sData.data.worldboss then
              self:attakcCallback(sData.data.worldboss)
            end
          else
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.worldboss then
                        if self and self.bgLayer then
                            BossBattleVoApi:onRefreshData(sData.data.worldboss)
                            self.bossState = BossBattleVoApi:getBossState()
                            if self.tv then
                              self.tv:reloadData()
                            end
                        end
                    end
                end
            end
            socketHelper:BossBattleInfo(onRequestEnd)
          end
        end
        socketHelper:BossBattleAttack(0,attakcCallback)
        self.btnItem:setVisible(false)
      end
    end
  else
    if self.bossPaotouLb then
      self.bossPaotouLb:setVisible(false)
      if self.bossPaotouLb:getParent() then
          self.bossPaotouLb:getParent():setVisible(false)
        end
    end
    if self.timerSpriteLv then
      self.timerSpriteLv:setVisible(false)
      self.timerSpritebg:setVisible(false)
    end
    if self.liveLb then
      self.liveLb:setVisible(false)
    end
    if self.btnItem then
      self.btnItem:setVisible(false)
    end
    if self.iconMask then
      self.iconMask:setVisible(true)
    end
    if bossState ==2 then--boss战即将开始
      if self.maskLb then
        self.maskLb:setVisible(true)
        self.maskLb:setString(getlocal("BossBattle_isComing"))
      end
       if self.CDTime then
        self.CDTime:setString(getlocal("BossBattle_bossStartTime",{G_getTimeStr(leftTime)}))
      end
    else
      if self.maskLb then
        self.maskLb:setVisible(true)
        self.maskLb:setString(getlocal("BossBattle_isDie"))
      end
       if self.CDTime then
        self.CDTime:setString(getlocal("BossBattle_bossComeTime",{G_getTimeStr(leftTime)}))
      end
    end
  end
end

function BossBattleDialogTab1:attakcCallback(data)
  
    if data then
      local params={}
      local uid=playerVoApi:getUid()
      if data.boss then
        local bossData = data.boss
        local damage = 0
        if bossData[3] then
          damage=(bossData[3])
        end
        if damage>=0 then
          params.damage=damage
          chatVoApi:sendUpdateMessage(15,params)
        end
      end
      BossBattleVoApi:onRefreshData(data)
      if self.tv then
        self.tv:reloadData()
      end
      self.destoryPaotou = BossBattleVoApi:getDestoryPaotouByHP((data.boss[2]-data.boss[3]),data.boss[5])
      if self.destoryPaotou and type(self.destoryPaotou)=="table" and SizeOfTable(self.destoryPaotou)>0 then
        local isKill = false
        for k,v in pairs(self.destoryPaotou) do
          if bossCfg.paotou[v] == 6 then
            isKill = true
          else
            local message={key="BossBattle_destory_chatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("BossBattle_name")}}
            chatVoApi:sendSystemMessage(message)
          end
        end
        if isKill==true then
            local message={key="BossBattle_kill_chatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("BossBattle_name")}}
            chatVoApi:sendSystemMessage(message)
        end
      end
    end
end
function BossBattleDialogTab1:tick()
  if self then
      self:refresh()
      self:refreshBossBook()
  end
end

-- 每秒校测是否取消预定自动攻击boss
function BossBattleDialogTab1:refreshBossBook()
    if BossBattleVoApi:getBossState()==3 and BossBattleVoApi:getBookStatus()==true and self.checkBook==false then
        self.checkBook = true
        local function bookCallBack()
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("worldBoss_book_cancel"),nil,self.layerNum+1,nil)
        end
        BossBattleVoApi:requestBossBook(bookCallBack,false)
    end
end

function BossBattleDialogTab1:dispose()
  CCTextureCache:sharedTextureCache():removeTextureForKey("ship/bossUiIcon.jpg")
  -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/world_ground.plist")
  -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/world_ground.pvr.ccz")
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
  --新版战斗图片
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")

  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage2.plist")
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage2.png")
  --旧版战斗图片
  -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/new_image_battle.plist")
  
  self.tankFireTb = nil

  if self.CDTime then
      self.CDTime:removeFromParentAndCleanup(true)
      self.CDTime = nil
  end

  if self.myDamageLb then
     self.myDamageLb:removeFromParentAndCleanup(true)
     self.myDamageLb = nil
  end

  if self.BossMainSP then
    self.BossMainSP:removeFromParentAndCleanup(true)
    self.BossMainSP = nil
  end
  self.btnItem = nil
  self.iconMask = nil
  self.maskLb = nil
  self.liveLb = nil
  self.timerSpriteLv = nil
  self.perLb = nil
  self.timerSpritebg = nil
  self.bossPaotouLb = nil
  self.attackSelfBtn = nil
  self.AttackSelfbgSp = nil

  self.selectMyselfAttack=nil
  self.bgLayer=nil
  self.layerNum=nil
  self.bossHp=nil
  self.destoryPaotou=nil
  self.checkBook = false
end


