littleHelperDialog=smallDialog:new()

function littleHelperDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.dialogWidth=540
    self.dialogHeight=750
    self.subTb = {}
    self.expandIdx={}
    self.expandHeight=500--435
    self.normalHeight=64
    self.cdLbTb = {}--问卷调查的倒计时LB
    self.questionNewTb = {}--问卷调查的新图标
    self.questionNewIcon = nil
    self.stragetyNewTb = {}--游戏攻略的新图标
    self.stragetyNewIcon = nil
    self.requireTvTb = {}
    self.noLbTb = {}
    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

--设置对话框里的tableView
function littleHelperDialog:init(layerNum)
    -- self.panelLineBg:setVisible(false)
    self.isTouch=nil
    self.layerNum=layerNum
    self.dialogLayer=CCLayer:create()

    local function nilFunc()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("littleHelper_bg.png",CCRect(270, 260, 1, 1),nilFunc)
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)


    local function close()
      PlayEffect(audioCfg.mouseClick)
      return self:close()
    end

    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    local helpDescLb = GetTTFLabelWrap(getlocal("littleHelperNew_desc"),G_t5,CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    helpDescLb:setAnchorPoint(ccp(0.5,0.5))
    helpDescLb:setPosition(ccp(165,self.dialogHeight - 94))
    self.bgLayer:addChild(helpDescLb)


    local skinVersion = G_getSkinVersion()
    if G_isIphone5()==true or G_isIphoneX() == true then
      if base.newMainUi==1 then
        require "luascript/script/config/gameconfig/littleHelperCfg2016_i5"
      else
        if skinVersion==0 then
          require "luascript/script/config/gameconfig/littleHelperCfg_i5"
        elseif skinVersion == 1 then
          require "luascript/script/config/gameconfig/littleHelperCfgNew_i5"
        end
      end
    else
      if base.newMainUi==1 then
        require "luascript/script/config/gameconfig/littleHelperCfg2016"
      else
        if skinVersion==0 then
          require "luascript/script/config/gameconfig/littleHelperCfg"
        elseif skinVersion == 1 then
          require "luascript/script/config/gameconfig/littleHelperCfgNew"
        end
      end
    end
    require "luascript/script/game/scene/gamedialog/helper/littleHelperGuide"

    local tvHeight = self.dialogHeight - 230 - 20
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvHeight),nil)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,10))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function littleHelperDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      local cellNum = 3
      if base.gameStrategy == 1 then
         cellNum = cellNum + 1
      end
      return cellNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       if self.expandIdx["k"..idx]~=nil then
          tmpSize=CCSizeMake(self.dialogWidth,self.expandHeight)
       else
          tmpSize=CCSizeMake(self.dialogWidth,self.normalHeight)
       end
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        self:loadCCTableViewCell(cell,idx)
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
      
   elseif fn=="ccScrollEnable" then
      if newGuidMgr:isNewGuiding()==true then
           return 0
      else
          for k,v in pairs(self.requireTvTb) do
              if v~=nil and v.getScrollEnable~=nil and v.getIsScrolled~=nil then
                  if v:getScrollEnable()==true and v:getIsScrolled()==true then
                      return 0
                  end
              end 
          end
          return 1
      end    
   end
end

--点击了cell或cell上某个按钮
function littleHelperDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        local showIndex = idx-1000
        if self.expandIdx["k"..showIndex]==nil then
          if showIndex == 2 and playerVoApi:getPlayerLevel() <  littleHelperVoApi:getQuestionLvLimit() then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("littleHelperNew_class4_lvLimit",{littleHelperVoApi:getQuestionLvLimit()}),30)
          else
            self.expandIdx["k"..showIndex]=showIndex
            self.tv:openByCellIndex(showIndex,self.normalHeight)
            -- 小助手打点 
            -- littleHelper0 每天玩家点击玩法介绍次数
            -- littleHelper1 每天玩家点击交互功能次数
            -- littleHelper2 每天玩家点击问卷调查次数
            -- littleHelper3 每天玩家点击游戏攻略次数

            local events={}
            events["littleHelper"..showIndex] = {type=1}
            statisticsHelper:behaviorEvents(events)
          end
        else
          if showIndex == 2 then
            self.cdLbTb = {}
          end
          local requireTv = self.requireTvTb[showIndex+1]
          if requireTv then
            requireTv:removeFromParentAndCleanup(true)
            requireTv = nil
            self.requireTvTb[showIndex+1] = nil
          end
          local noLb = self.noLbTb[showIndex+1]
          if noLb then
            noLb:removeFromParentAndCleanup(true)
            noLb = nil
            self.noLbTb[showIndex+1] = nil
          end

          self.expandIdx["k"..showIndex]=nil
          self.tv:closeByCellIndex(showIndex,self.expandHeight)
        end
    end
end

--创建或刷新CCTableViewCell
function littleHelperDialog:loadCCTableViewCell(cell,idx,refresh)
       local showIndex = idx+1
       local expanded=false
       if self.expandIdx["k"..idx]==nil then
          expanded=false
       else
          expanded=true
       end
       if expanded then
          cell:setContentSize(CCSizeMake(self.dialogWidth, self.expandHeight))
       else
          cell:setContentSize(CCSizeMake(self.dialogWidth, self.normalHeight))
       end

       local function cellClick(hd,fn,idx)
            return self:cellClick(idx)
       end
       local headerSprie =LuaCCSprite:createWithSpriteFrameName("littleHelper_bar.png",cellClick)
       headerSprie:setAnchorPoint(ccp(0.5,0))
       headerSprie:setTag(1000+idx)
       headerSprie:setTouchPriority(-(self.layerNum-1)*20-3)
       headerSprie:setPosition(ccp(self.dialogWidth/2,cell:getContentSize().height-headerSprie:getContentSize().height));
       cell:addChild(headerSprie)

       local lbName=GetTTFLabel(getlocal("littleHelperNew_class"..showIndex),G_t8)
       lbName:setAnchorPoint(ccp(0,0.5))
       lbName:setPosition(45,headerSprie:getContentSize().height/2)
       headerSprie:addChild(lbName)

       if showIndex == 3 and littleHelperVoApi:checkIfHadNewQuestion() == true then
          local newIcon=CCSprite:createWithSpriteFrameName("littleHelper_new.png")
          newIcon:setPosition(ccp(24,headerSprie:getContentSize().height/2))
          headerSprie:addChild(newIcon)
          self.questionNewIcon = newIcon
       elseif showIndex == 4 and littleHelperVoApi:checkIfHadNewStrategy() == true then
          local newIcon=CCSprite:createWithSpriteFrameName("littleHelper_new.png")
          newIcon:setPosition(ccp(24,headerSprie:getContentSize().height/2))
          headerSprie:addChild(newIcon)
          self.stragetyNewIcon = newIcon
       end
               
       local btn=CCSprite:createWithSpriteFrameName("littleHelper_arrow.png")
       if expanded==false then
          btn:setRotation(0)
       else
          btn:setRotation(90)
       end
       btn:setPosition(ccp(headerSprie:getContentSize().width-btn:getContentSize().width-15,headerSprie:getContentSize().height/2))
       headerSprie:addChild(btn)

       if expanded==true then --显示展开信息
          local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
          exBg:setAnchorPoint(ccp(0,0))
          exBg:setContentSize(CCSize(self.dialogWidth-20,self.expandHeight-54))
          exBg:setPosition(ccp(10,0))
          cell:addChild(exBg)
          self:exbgCellForIndex(showIndex,exBg)
       end

end

function littleHelperDialog:exbgCellForIndex(subIndex,parent)
  local btnStr
  if self.subTb[subIndex] == nil then
    if subIndex == 1 then
      self.subTb[1] = littleHelperVoApi:getHelperCfgByIndex(1)
    elseif subIndex == 2 then
      self.subTb[2]= littleHelperVoApi:getHelperCfgByIndex(2)
    elseif subIndex == 3 then
      local function onRequestEnd()
        self.subTb[3] = littleHelperVoApi:getShowQuestions()
        self:showContent(subIndex,parent)
      end
      littleHelperVoApi:getQuestionData(onRequestEnd)
      do return end
    else
      self.subTb[4]=littleHelperVoApi:getHelperCfgByIndex(3)
    end
  end
  --问卷调查中过期的不再显示
  if subIndex == 3 then
      self.cdLbTb = {}
      self.questionNewTb = {}
      self.subTb[3] = littleHelperVoApi:getShowQuestions()
  elseif subIndex == 4 then
      self.stragetyNewTb = {}
  end 
  self:showContent(subIndex,parent)
end

function littleHelperDialog:showContent(subIndex,parent)
  local subNum = SizeOfTable(self.subTb[subIndex])
  if subNum > 0 then
    local btnStr
    if subIndex == 1 or subIndex == 2 then
      btnStr = getlocal("activity_heartOfIron_goto")
    else
      btnStr = getlocal("alliance_list_check_info")
    end
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return subNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(parent:getContentSize().width,60)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local subCfg = self.subTb[subIndex][idx+1]
            if subCfg then
              local posY = 30
              local showName = (subIndex == 3) and G_getMsgByLanguage(subCfg.name) or subCfg.name
              local lbName=GetTTFLabelWrap(showName,G_t4,CCSizeMake(self.dialogWidth - 150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
              lbName:setAnchorPoint(ccp(0,0.5))
              lbName:setPosition(65,posY)
              cell:addChild(lbName)

              if subIndex == 3 and subCfg.endTs then
                if subCfg.endTs > base.serverTime then
                  local timestr=G_getTimeStr(subCfg.endTs - base.serverTime)
                  local cdTimeLb = GetTTFLabel(timestr,G_t6)
                  cdTimeLb:setAnchorPoint(ccp(0.5,0.5))
                  cdTimeLb:setPosition(ccp(parent:getContentSize().width/2,posY))
                  cell:addChild(cdTimeLb)
                  self.cdLbTb[idx+1] = cdTimeLb
                else
                  local overLb = GetTTFLabel(getlocal("activity_heartOfIron_over"),G_t11)
                  overLb:setAnchorPoint(ccp(0.5,0.5))
                  overLb:setPosition(ccp(parent:getContentSize().width/2,posY))
                  cell:addChild(overLb)
                end
                if subCfg:getIsNew() == true then
                  local newsTip=CCSprite:createWithSpriteFrameName("littleHelper_new.png")
                  newsTip:setPosition(ccp(40,posY))
                  cell:addChild(newsTip)
                  self.questionNewTb[idx+1] = newsTip
                end
              elseif subIndex == 4 and littleHelperVoApi:checkIfIsNewStrategy(subCfg.id) == true then
                  local newsTip=CCSprite:createWithSpriteFrameName("littleHelper_new.png")
                  newsTip:setPosition(ccp(40,posY))
                  cell:addChild(newsTip)
                  self.stragetyNewTb[idx+1] = newsTip
              end

              local  function touch1()
                  -- 0604添加tv拖动判断
                  if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                      if littleHelperGuide and littleHelperGuide.isGuiding==true then
                        do return end
                      end
                      PlayEffect(audioCfg.mouseClick)
                      if subIndex == 1 or subIndex == 2 then
                        self:close()
                        if subCfg.event == "addFriends" then
                          if G_checkClickEnable()==false then
                              do
                                  return
                              end
                          end
                          if newGuidMgr:isNewGuiding()==true then
                            do return end
                          end
                          
                          chatVoApi:showChatDialog(self.layerNum+1,0)
                        elseif subCfg.event=="toLookRank" then
                          rankVoApi:clear()
                          require "luascript/script/game/scene/gamedialog/rankDialog"
                          local td=rankDialog:new()
                          local tbArr={getlocal("RankScene_power"),getlocal("RankScene_star"),getlocal("RankScene_honor")}
                          local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("rank"),false,3)
                          sceneGame:addChild(dialog,3)
                        elseif subCfg.event == "toStory" then
                          mainUI:reloadTv()
                        elseif subCfg.event =="toDailyTask" then
                          mainUI:reloadTv()
                        end
                        local homeBuild
                        if subCfg.homeBuild~=nil then
                          homeBuild=subCfg.homeBuild
                        end

                        if subCfg.stepid then
                          littleHelperGuide:toNextStep(tonumber(subCfg.stepid),homeBuild)
                        end
                      elseif subIndex == 3 then
                          local questionVo = littleHelperVoApi:getQuestionById(subCfg.id)
                          if questionVo then
                              if questionVo:getFinished() == 1 then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage29010"),30)
                                do return end
                              end
                              if questionVo.endTs and base.serverTime >= questionVo.endTs then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("littleHelperNew_questionOver"),30)
                                do return end
                              end

                            local function showDetail()
                              local showName = G_getMsgByLanguage(questionVo.name)
                              require "luascript/script/game/scene/gamedialog/helper/littleHelperQuestionDialog"
                              local td=littleHelperQuestionDialog:new(questionVo)
                              local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,showName,true,self.layerNum+1)
                              sceneGame:addChild(dialog,self.layerNum+1)

                              if questionVo:getIsNew() == true then
                                littleHelperVoApi:viewNewQuestion(questionVo.id)
                                if self and self.questionNewTb and self.questionNewTb[idx+1] then
                                  self.questionNewTb[idx+1]:setVisible(false)
                                end
                                if self and self.questionNewIcon and littleHelperVoApi:checkIfHadNewQuestion() == false then
                                  self.questionNewIcon:setVisible(false)
                                end
                              end
                            end
                            if questionVo.content then
                              showDetail()
                            else
                              littleHelperVoApi:getQuestionDetail(questionVo.id,showDetail)
                            end
                          end
                      else
                        require "luascript/script/game/scene/gamedialog/helper/littleHelperStrategyDialog"
                        local td=littleHelperStrategyDialog:new(subCfg.id)
                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,subCfg.name,true,self.layerNum+1)
                        sceneGame:addChild(dialog,self.layerNum+1)
                        
                        if littleHelperVoApi:checkIfIsNewStrategy(subCfg.id) == true then
                          littleHelperVoApi:viewNewGameStrategy(subCfg.id)
                          if self and self.stragetyNewTb and self.stragetyNewTb[idx+1] then
                            self.stragetyNewTb[idx+1]:setVisible(false)
                          end
                          if self and self.stragetyNewIcon and littleHelperVoApi:checkIfHadNewStrategy() == false then
                            self.stragetyNewIcon:setVisible(false)
                          end
                        end

                      end
                  end
              end
              local goItem = GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",touch1,11,btnStr,G_t11)
              local goBtn = CCMenu:createWithItem(goItem)
              goBtn:setPosition(ccp(self.dialogWidth - 80,posY))
              goBtn:setTouchPriority(-(self.layerNum-1)*20-3)
              cell:addChild(goBtn)

              local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
              lineSp:setScaleX((self.dialogWidth - 40)/lineSp:getContentSize().width)
              lineSp:setPosition(ccp(self.dialogWidth/2,0))
              cell:addChild(lineSp)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(parent:getContentSize().width,parent:getContentSize().height),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,0))
    if subNum > 7 then
      listTv:setMaxDisToBottomOrTop(120)
    end
    parent:addChild(listTv)
    self.requireTvTb[subIndex] = listTv
  else
    local noLb = GetTTFLabelWrap(getlocal("email_zanwu"),G_t5,CCSizeMake(parent:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noLb:setAnchorPoint(ccp(0.5,0.5))
    noLb:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height/2+100))
    parent:addChild(noLb)
    self.noLbTb[subIndex] = noLb
  end
end

function littleHelperDialog:tick()
  if self.expandIdx["k2"] ~= nil and self.cdLbTb and self.subTb and self.subTb[3] then
    for k,v in pairs(self.cdLbTb) do
      if v then
        local subCfg = self.subTb[3][k]
        if subCfg.endTs then
          if subCfg.endTs > base.serverTime then
            local timestr=G_getTimeStr(subCfg.endTs - base.serverTime)
            v:setString(timestr)
          else
            v:setString(getlocal("activity_heartOfIron_over"))
            self.cdLbTb[k] = nil
          end
        end
      end
    end
  end
end

function littleHelperDialog:dispose()
    if mainUI and mainUI.removeLittleHelperDialog then
      mainUI:removeLittleHelperDialog()
    end

    G_rp("public/allianceDomain/allianceDomainImage2")

    self.dialogWidth=nil
    self.dialogHeight=nil
    self.subTb = nil
    self.expandIdx=nil
    self.expandHeight=nil
    self.normalHeight=nil
    self.cdLbTb = nil--问卷调查的倒计时LB
    self.questionNewTb = nil--问卷调查的新图标
    self.questionNewIcon = nil
    self.stragetyNewTb = nil
    self.stragetyNewIcon = nil
    self.requireTvTb = nil
    self.noLbTb = nil
    self=nil
end

