
heroTotalDialog=commonDialog:new()

function heroTotalDialog:new(layerNum,notCheckGuid)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.notCheckGuid = notCheckGuid--关闭引导判断
    self.isShowTip=false
    self.tipForHeroTrial = nil--将领寻访提示

    self.tipForHeroEquipLab = nil--装备研究所
    G_ap("public/hero/heroImageNoPressed")
    G_ap("public/hero/heroTotalTexture")
    return nc
end

function heroTotalDialog:initFunctionTb()
  local function callBack1()
      if playerVoApi:getPlayerLevel()<heroCfg.heroOpenLevel then
        chapterTaskVoApi:stopCurStep()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{heroCfg.heroOpenLevel}),G_t5)
        do return end
      end
      
      heroVoApi:showHeroGetDialog(self.layerNum+1)
  end
  local function callBack2()
        heroVoApi:showTotalDialog(self.layerNum+1)
  end

  local function callBack11()
      local td=smallDialog:new()
      local tabStr = {}
      table.insert(tabStr, "")
      for i=13,1,-1 do
        table.insert(tabStr, getlocal("recruitHeroDes"..i))
      end
      table.insert(tabStr, "")


      local colorTb = {nil,nil,nil,nil,nil,nil,nil,nil,nil}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,colorTb)
      sceneGame:addChild(dialog,self.layerNum+1)
  end
  local function callBack12()
      local td=smallDialog:new()
      local str1 = getlocal("manageHeroDes1")
      local str2 = getlocal("manageHeroDes2")
      local str3 = getlocal("manageHeroDes3")
      local tabStr = {" ",str3,str2,str1," "}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

  self.functionTb={
      {icon="heroManageNew.png",nameKey="heroManage",callBack=callBack2,callBack2=callBack12},
      {icon="recruitIconNew.png",nameKey="recruitTitle"},
      {icon="minister_icon.png", nameKey="heroMiniSter_title"},
      -- {icon="heroEquipLabIcon.png",nameKey="equip_lab_title"},
      {icon="heroTrialIcon.png",nameKey="heroTrial_title"},
      {icon="adj_main_icon.png", nameKey="heroAdjutant_title"},
      {icon="adj_main_icon.png", nameKey="activity_jlxy_title"},
  }

  local playerLV = playerVoApi:getPlayerLevel()

  if playerVoApi:getPlayerLevel()<heroCfg.heroOpenLevel then
      self.functionTb[2].unlockStr=getlocal("elite_challenge_unlock_level", {heroCfg.heroOpenLevel})
  else
      self.functionTb[2].callBack=callBack1
      self.functionTb[2].callBack2=callBack11
  end

  --将领副官
  if heroAdjutantVoApi:isOpen() then
      local function callBack()
          local heroList = heroVoApi:getHeroList()
          local heroCount = SizeOfTable(heroList)
          if heroCount <= 0 then
              smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("heroAdjutant_notHeroTips"), 30)
              do return end
          end
          require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantDialog"
          local td = heroAdjutantDialog:new(self.layerNum + 1)
          local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("heroAdjutant_title"),true,self.layerNum+1)
          sceneGame:addChild(dialog, self.layerNum + 1)
          if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep>=80 and otherGuideMgr.curStep<=81)then
              otherGuideMgr:endNewGuid()
          end
      end
      local function callBack2()
          local td = smallDialog:new()
          local tabStr = {
              " ",
              getlocal("heroAdjutant_explainInfo4"),
              getlocal("heroAdjutant_explainInfo3"),
              getlocal("heroAdjutant_explainInfo2"),
              getlocal("heroAdjutant_explainInfo1"),
              " "
          }
          local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
          sceneGame:addChild(dialog,self.layerNum+1)
      end
      self.functionTb[5].callBack=callBack
      self.functionTb[5].callBack2=callBack2
    elseif base.adjSwitch == 0 then
      self.functionTb[5].unlockStr=getlocal("resourceWar_lb4")
    elseif base.adjSwitch == 1 and playerVoApi:getPlayerLevel() < heroAdjutantVoApi:getOpenLv() then
      self.functionTb[5].unlockStr=getlocal("equip_explore_unlock", {heroAdjutantVoApi:getOpenLv()})
    end

  --内政官
  if heroMinisterVoApi:isOpen() then
      local function callBack()
          heroVoApi:showHeroMiniSterDialog(self.layerNum)
      end
      local function callBack2()
          local td = smallDialog:new()
          local tabStr = {" "}
          local len=13
          for i=1,len do
             table.insert(tabStr, getlocal("heroMiniSter_info"..(len-i+1)))
          end
          table.insert(tabStr, "")
          local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
          sceneGame:addChild(dialog,self.layerNum+1)
      end

      self.functionTb[3].callBack=callBack
      self.functionTb[3].callBack2=callBack2
  elseif base.minister == 0 then
      self.functionTb[3].unlockStr=getlocal("resourceWar_lb4")
  elseif base.minister == 1 and playerVoApi:getPlayerLevel() < ministerCfg.openLv then
      self.functionTb[3].unlockStr=getlocal("equip_explore_unlock", {ministerCfg.openLv})
  end

  ------------------------------------------------------------------------------------------------------------
  ------严重预警，将领试炼opendialog的逻辑如果更改，则global内的G_gotoDialog需要同步修改----------
  ------------------------------------------------------------------------------------------------------------
    if base.heroTrial==1 and playerVoApi:getPlayerLevel()>=heroTrialVoApi:getLevelLimit() then
        local taskList = heroTrialVoApi:getTaskList()
        local selectedTask = heroTrialVoApi:getSelectedTask()
        --第一次计算任务列表并且将领授勋开放时要先走将领授勋的引导
        if selectedTask ==nil and (taskList == nil  or  SizeOfTable(taskList) == 0) and heroTrialCanGuid == true and self.notCheckGuid ~= true then
            eventDispatcher:dispatchEvent("hero.guidHeroTrial")
        end
        local function callBack()
            local function showDialog()
                require "luascript/script/game/scene/gamedialog/heroDialog/heroTrialDialog"
                local td=heroTrialDialog:new(self)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroTrial_title"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)

                if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep>=10 and otherGuideMgr.curStep<=12)then
                    otherGuideMgr:toNextStep(11)
                end
            end
            
            local taskList = heroTrialVoApi:getTaskList()
            local selectedTask = heroTrialVoApi:getSelectedTask()
            if selectedTask ==nil and (taskList == nil  or  SizeOfTable(taskList) == 0) then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        showDialog()
                    end
                end
                socketHelper:heroTrialDataGet(0,0,onRequestEnd)
            elseif selectedTask ~= nil then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data.annealog then
                            heroTrialVoApi:updateHelpList(sData.data.annealog)
                        end
                        showDialog()
                    end
                end
                socketHelper:heroTrialDataGet(3,nil,onRequestEnd)
            else
                showDialog()
            end
        end
        local function callBack2()
            local td=smallDialog:new()
            local str1 = getlocal("heroTrial_tip1", {base.minister+1})
            local str2 = getlocal("heroTrial_tip2")
            local str3 = getlocal("heroTrial_tip3")
            local str4 = getlocal("heroTrial_tip4")
            local tabStr = {" ",str4,str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        self.functionTb[4].callBack=callBack
        self.functionTb[4].callBack2=callBack2
    elseif base.heroTrial == 0 then
        self.functionTb[4].unlockStr=getlocal("resourceWar_lb4")
    elseif base.heroTrial == 1 and playerVoApi:getPlayerLevel() < heroTrialVoApi:getLevelLimit() then
        self.functionTb[4].unlockStr=getlocal("equip_explore_unlock", {heroTrialVoApi:getLevelLimit()})
    end

    -- 将领学院
    local heroCollegeNeedLv = heroCollegeVoApi:getConfig("levelLimit")
    if heroCollegeVoApi:checkSwitchOpen() == true and playerLV >= heroCollegeNeedLv then
        local function callBack()
            local function closeCallBack()
            end
            heroCollegeVoApi:showMainDialog(self.layerNum+1, closeCallBack)
        end
        local function callBack2()
            local td = smallDialog:new()
            local tabStr = {
                " ",
                getlocal("ac_jlxy_info5"),
                getlocal("ac_jlxy_info4"),
                getlocal("ac_jlxy_info3"),
                getlocal("ac_jlxy_info2"),
                getlocal("ac_jlxy_info1"),
                " "
            }
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        self.functionTb[6].callBack=callBack
        self.functionTb[6].callBack2=callBack2
    elseif heroCollegeVoApi:checkSwitchOpen() == false then
        self.functionTb[6].unlockStr=getlocal("resourceWar_lb4")
    elseif playerLV < heroCollegeNeedLv then
        self.functionTb[6].unlockStr=getlocal("equip_explore_unlock", {heroCollegeNeedLv})
    end

end

--设置对话框里的tableView
function heroTotalDialog:initTableView()
    base.commonDialogOpened_WeakTb["heroTotalDialog"]=self
    self:initFunctionTb()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 75), {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=6, opacity=0})

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.tvH=G_SH-75
    G_addSp_noPlist(self.bgLayer, "public/hero/heroMainBkg.jpg", ccp(0, self.tvH), {anchorCcp=ccp(0, 1), childNum=0})

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv, 5)

    -- local heroTb1=heroVoApi:getHeroList()
    -- local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    -- if state and state ~= "false" and taskCfg.type == "jq30" then
    --     for k, v in pairs(heroTb1) do
    --         if v.level < taskCfg.num[2] then
    --             chapterTaskVoApi:setGuideState(true,taskCfg,5)
    --             chapterTaskVoApi:startCurStep()
    --         end
    --     end
    -- end

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroTotalDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 970
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local function onSelectAll(a,b,tag)
            if(checkTvScroll() == false)then
                do return end
            end

            if self.functionTb[tag] and self.functionTb[tag].callBack then
                self.functionTb[tag].callBack()
            end
        end

        local function infoFun(a,b,tag)
            if(checkTvScroll() == false)then
                do return end
            end
            
            if self.functionTb[tag] and self.functionTb[tag].callBack2 then
                self.functionTb[tag].callBack2()
            end
        end

        local sy=cellH
        local posTb={ccp(320, sy-130), ccp(175, sy-380), ccp(465, sy-380), ccp(175, sy-618), ccp(465, sy-618), ccp(320, sy-850)}
        for i=1,6 do
            local bkgSp=G_addSp(cell, posTb[i], "hero_main_img"..i..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=onSelectAll, tag=i})
            local bkgW=G_getW(bkgSp)
            local bkgH=G_getH(bkgSp)

            local nameStr=getlocal(self.functionTb[i].nameKey)
            local nameLbW = bkgW*0.58
            local iPosY = bkgH - 5
            if i==1 or i==6 then
                nameLbW = bkgW*0.4
                iPosY = bkgH - 30
                if i == 6 then
                    iPosY = bkgH - 10
                end
            end
            G_addWrapLb(bkgSp, ccp(i==6 and 245 or bkgW-5, 28), nameStr, G_getLS(25,18), nameLbW, {anchorCcp=ccp(1,0.5), lbType="center"})

            if self.functionTb[i] and self.functionTb[i].callBack2 then
                G_addSp(bkgSp, ccp(bkgW-5, iPosY), "new_info_btn.png", {anchorCcp=ccp(1,1), layerNum=self.layerNum, callFun=infoFun, touchNum=4, tag=i})
            elseif self.functionTb[i] and self.functionTb[i].unlockStr then
                G_addScale9Sp(bkgSp, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bkgSp), G_getH(bkgSp)), {anchorCcp=ccp(0,0)} )
                G_addWrapLb(bkgSp, ccp(0,G_getH(bkgSp)*0.5), self.functionTb[i].unlockStr, G_getLS(22,20), G_getW(bkgSp), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed, lbType="center"})
            end
        end

       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击了cell或cell上某个按钮
function heroTotalDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end

function heroTotalDialog:tick()
    if self and self.isShowTip~=heroVoApi:isHasFreeLottery() then
        if self.tv then
            self.tv:reloadData()
        end
        self.isShowTip=heroVoApi:isHasFreeLottery()
    else
      local heroTrialShowTip = false
      if base.heroTrial==1 and playerVoApi:getPlayerLevel()>=heroTrialVoApi:getLevelLimit() then
          local selectedTask = heroTrialVoApi:getSelectedTask()
          if selectedTask == nil or  heroTrialVoApi:checkIfCanGetReward() == true then
            heroTrialShowTip = true
          end
      end
      if self.tipForHeroTrial and self.tipForHeroTrial:isVisible() ~= heroTrialShowTip then
          self.tipForHeroTrial:setVisible(heroTrialShowTip)
      end

      if self.tipForManager and self.tipForManager:isVisible()==true then
          if heroVoApi:checkHasHeroCanUpgrade()==false then
              self.tipForManager:setVisible(false)
          end
      end

      local heroEquipLabShowTip = false
      if base.he==1 then
        local equipOpenLv=base.heroEquipOpenLv or 30
        if playerVoApi:getPlayerLevel()>= equipOpenLv and heroEquipVoApi:checkIfHasFreeLottery() == true then
          heroEquipLabShowTip = true
        end
      end
      if self.tipForHeroEquipLab and self.tipForHeroEquipLab:isVisible() ~= heroEquipLabShowTip then
          self.tipForHeroEquipLab:setVisible(heroEquipLabShowTip)
      end
    end
end

function heroTotalDialog:gotoCellByIdx(idx)
  if self.functionTb and self.functionTb[idx+1] and self.functionTb[idx+1].callBack then
    self.functionTb[idx+1].callBack()
  end
end

function heroTotalDialog:dispose()
    base.commonDialogOpened_WeakTb["heroTotalDialog"]=nil
    G_rp("public/hero/heroImageNoPressed")
    -- G_rp("public/hero/heroMain")
    G_rj("public/hero/heroMainBkg.jpg")
    G_releaseHeroImage()
    self.expandIdx=nil
    self.isShowTip=false
    self.notCheckGuid = nil

    self.tipForHeroTrial = nil
    self.tipForHeroEquipLab = nil

    self=nil
    G_rp("public/hero/heroTotalTexture")
end




