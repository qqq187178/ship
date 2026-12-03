--新版小助手调研界面
littleHelperQuestionDialog=commonDialog:new()

function littleHelperQuestionDialog:new(questionData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.questionData = questionData
    self.questionLbTb = {}
    self.selectedTb = {}
    self.sendItem = nil
    self.cdLb = nil
    self.rewardGet = false
    self.questionIndex = 1--当前题目index
    self.questionLb = nil--当前简答题lb，输入用
    self.questionId = nil--当前简答题id，输入用
    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    spriteController:addPlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:addTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")
    return nc
end

--设置对话框里的tableView
function littleHelperQuestionDialog:initTableView()
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 410-80))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 320+80))

    local cdBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    cdBgSp:setAnchorPoint(ccp(0.5,0))
    cdBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSize.height-140))
    self.bgLayer:addChild(cdBgSp)

    self.cdLb = GetTTFLabelWrap(getlocal("costTime1",{G_getTimeStr(self.questionData.endTs - base.serverTime)}),G_t5,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.cdLb:setAnchorPoint(ccp(0.5,0.5))
    self.cdLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSize.height-115))
    self.bgLayer:addChild(self.cdLb)

    self.tvHeight = self.panelLineBg:getContentSize().height - 4 - 50
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,self.panelLineBg:getPositionY()+4))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(20)


    local preItem,nextItem
    local btnY = 355
    local maxIndex = SizeOfTable(self.questionData.content)
    local indexLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{self.questionIndex,maxIndex}),G_t5)
    indexLb:setAnchorPoint(ccp(0.5,0.5))
    indexLb:setPosition(G_VisibleSizeWidth*0.5,btnY)
    self.bgLayer:addChild(indexLb)

    local function preHandler(tag,object)
        if self.rewardGet == true then
          do return end
        end
        PlayEffect(audioCfg.mouseClick)
        if self.questionIndex > 1 then
          self.questionIndex = self.questionIndex - 1
          indexLb:setString(getlocal("ac_redbagback_lb3",{self.questionIndex,maxIndex}))
          self:removeEditBox()
          self.tv:reloadData()
        end
        preItem:setEnabled(self.questionIndex > 1)
        nextItem:setEnabled(self.questionIndex < SizeOfTable(self.questionData.content))
    end
    preItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",preHandler,nil,getlocal("littleHelperNew_question_pre"),G_t8,11)
    preItem:setEnabled(false)
    local preMenu=CCMenu:createWithItem(preItem)
    preMenu:setPosition(ccp(G_VisibleSizeWidth*0.5 - 140,btnY))
    preMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(preMenu)

    local function nextHandler(tag,object)
        if self.rewardGet == true then
          do return end
        end
        PlayEffect(audioCfg.mouseClick)
        if self.questionIndex < SizeOfTable(self.questionData.content) then
          self.questionIndex = self.questionIndex + 1
          indexLb:setString(getlocal("ac_redbagback_lb3",{self.questionIndex,maxIndex}))
          self:removeEditBox()
          self.tv:reloadData()
        end
        preItem:setEnabled(self.questionIndex > 1)
        nextItem:setEnabled(self.questionIndex < SizeOfTable(self.questionData.content))
    end
    nextItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",nextHandler,nil,getlocal("littleHelperNew_question_next"),G_t8,11)
    local nextMenu=CCMenu:createWithItem(nextItem)
    nextMenu:setPosition(ccp(G_VisibleSizeWidth*0.5+140,btnY))
    nextMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(nextMenu)

    local function nilFun()
    end
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),nilFun)
    rewardBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,160))
    rewardBg:setAnchorPoint(ccp(0.5,0.5))
    rewardBg:setPosition(ccp(G_VisibleSizeWidth/2,230))
    self.bgLayer:addChild(rewardBg)

    local rewardTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    rewardTitleBg:setAnchorPoint(ccp(0.5,1))
    rewardTitleBg:setPosition(rewardBg:getContentSize().width/2,rewardBg:getContentSize().height)
    rewardBg:addChild(rewardTitleBg)

    local rewardLb = GetTTFLabelWrap(getlocal("award"),G_t10,CCSizeMake(rewardBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardLb:setAnchorPoint(ccp(0.5,0.5))
    rewardLb:setPosition(rewardTitleBg:getContentSize().width/2,rewardTitleBg:getContentSize().height/2+5)
    rewardTitleBg:addChild(rewardLb)

    local rewardTb = FormatItem(self.questionData.reward,true,true)
    local startX = (G_VisibleSizeWidth - SizeOfTable(rewardTb) * 120) * 0.5 + 60
    for k,v in pairs(rewardTb) do
        local icon, iconScale = G_getItemIcon(v, 100, true, self.layerNum,nil,nil,nil,nil,nil,true)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-5)
        icon:setPosition(ccp(startX+(k-1)*120,65))
        rewardBg:addChild(icon)
    end
    
    local descLb = GetTTFLabelWrap(getlocal("littleHelperNew_questionReward"),G_t15,CCSizeMake(G_VisibleSizeWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth/2,123))
    self.bgLayer:addChild(descLb)

    local function commitHandler(tag,object)
        if self.rewardGet == true then
          do return end
        end
        PlayEffect(audioCfg.mouseClick)
        if self.questionData and self.questionData.endTs and base.serverTime >= self.questionData.endTs then
           smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("littleHelperNew_questionOver2"),30)
           do return end
        end
        local function commitBack()
            self:close()
            -- self.rewardGet = true
            -- self:updateCommit()
        end
        littleHelperVoApi:commitQuestion(self.questionData.id,self.selectedTb,commitBack)
    end
    self.commitItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",commitHandler,nil,getlocal("littleHelperNew_commit"),G_t8,11)
    self.commitItem:setEnabled(false)
    local commitMenu=CCMenu:createWithItem(self.commitItem)
    commitMenu:setPosition(ccp(G_VisibleSizeWidth/2,60))
    commitMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(commitMenu)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function littleHelperQuestionDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      return 1
   elseif fn=="tableCellSizeForIndex" then
      local cellHeight = self:getCellHeight(self.questionIndex)
      return  CCSizeMake(G_VisibleSizeWidth-40,cellHeight)
   elseif fn=="tableCellAtIndex" then
      local cell=CCTableViewCell:new()
      cell:autorelease()
      local question = self.questionData.content[self.questionIndex]
      local answerType = question.type or 1--题目类型 1 单选 2 简答 3多选
      local showLbTb = self.questionLbTb[self.questionIndex]
      if showLbTb then
        local posy = showLbTb.height - 10
        local questionTitleLb = showLbTb.titleLb
        questionTitleLb:setPosition(ccp(20,posy))
        cell:addChild(questionTitleLb)
        posy = posy - questionTitleLb:getContentSize().height-10
        
        if answerType == 2 then
          posy = posy - 10
          local msg = self.selectedTb[question.id] or getlocal("littleHelperNew_question_default")
          local textLabel2=GetTTFLabelWrap(msg,G_t11,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
          local declarationEditBox
          local function touch2(hd,fn,idx)
              PlayEffect(audioCfg.mouseClick)
              self:addEditBox()
              -- declarationEditBox:setVisible(true)
          end
          local declarationBg =LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),touch2)
          declarationBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,posy))
          declarationBg:setAnchorPoint(ccp(0,0))
          declarationBg:setPosition(ccp(0,0))
          declarationBg:setIsSallow(false)
          declarationBg:setTouchPriority(-(self.layerNum-1)*20-2)
          cell:addChild(declarationBg)

          textLabel2:setAnchorPoint(ccp(0,1))
          textLabel2:setPosition(ccp(10,declarationBg:getContentSize().height-5))
          declarationBg:addChild(textLabel2)

          self.questionLb = textLabel2
          self.questionId = question.id
        else
          local questionTypeLb = showLbTb.typeLb
          questionTypeLb:setPosition(ccp(20,posy))
          cell:addChild(questionTypeLb)
          posy = posy - questionTypeLb:getContentSize().height-20
          local maxLen = SizeOfTable(showLbTb.answerLb)
          local checkIconTb = {}
          for i=1,maxLen do
            local function checkClick(hd,fn,idx)
              if self.rewardGet == true then
                do return end
              end
              if answerType == 1 then
                self.selectedTb[question.id] = idx
                for j=1,maxLen do
                  if j == idx then
                     checkIconTb[j]:setVisible(true)
                  else
                     checkIconTb[j]:setVisible(false)
                  end
                end
              elseif answerType == 3 then
                if self.selectedTb[question.id] == nil then
                  self.selectedTb[question.id] = {}
                  for j=1,maxLen do
                    self.selectedTb[question.id][j] = 0
                  end
                end
                if self.selectedTb[question.id][i] == 0 then
                  self.selectedTb[question.id][i] = 1
                  checkIconTb[i]:setVisible(true)
                else
                  self.selectedTb[question.id][i] = 0
                  checkIconTb[i]:setVisible(false)
                end
              end
              self:updateCommit()
            end
            local checkBg = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",checkClick)
            checkBg:setAnchorPoint(ccp(1,0.5))
            checkBg:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(checkBg)
            checkBg:setTag(i)

            local checkIcon = CCSprite:createWithSpriteFrameName("alien_stone_check_flag.png")
            checkIcon:setPosition(getCenterPoint(checkBg))
            checkBg:addChild(checkIcon)
            checkIcon:setVisible(false)
            checkIconTb[i]=checkIcon

            if self.selectedTb[question.id] then
              if type(self.selectedTb[question.id]) == "table" then
                checkIcon:setVisible(self.selectedTb[question.id][i] == 1)
              else
                checkIcon:setVisible(self.selectedTb[question.id] == i)
              end
            end

            local answerLb = showLbTb.answerLb[i]
            cell:addChild(answerLb)
            local hangH = showLbTb.answerH[i]
            answerLb:setPosition(ccp(60,posy-hangH/2))
            posy = posy - hangH -20
            checkBg:setPosition(ccp(answerLb:getPositionX()-5,answerLb:getPositionY()))
          end
        end
      end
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
           return 1
      end    
   end
end

function littleHelperQuestionDialog:getCellHeight(questionIndex)
  local cellHeight = 10
  local question = self.questionData.content[questionIndex]
  local lbTb = {}
  if question then
    local showTitle = G_getMsgByLanguage(question.title)
    local questionTitleLb = GetTTFLabelWrap(showTitle,G_t4,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    questionTitleLb:setAnchorPoint(ccp(0,1))
    cellHeight = questionTitleLb:getContentSize().height + 10
    lbTb.titleLb = questionTitleLb

    if question.type == 2 then--简答题
      cellHeight = self.tvHeight - 70
    else--单选或多选
      local questionTypeLb = GetTTFLabelWrap(getlocal("littleHelperNew_question_type"..question.type),18,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      questionTypeLb:setAnchorPoint(ccp(0,1))
      cellHeight = cellHeight + questionTypeLb:getContentSize().height + 20
      lbTb.typeLb = questionTypeLb
      local answer = question.answer
      lbTb.answerLb = {}
      lbTb.answerH = {}
      local lineH = 0
      for i=1,SizeOfTable(answer) do
        local showAnswer = G_getMsgByLanguage(answer[i])
        local answerLb = GetTTFLabelWrap(showAnswer,G_t5,CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        answerLb:setAnchorPoint(ccp(0,0.5))
        lbTb.answerH[i] = answerLb:getContentSize().height
        cellHeight = cellHeight + lbTb.answerH[i] + 20
        lbTb.answerLb[i]=answerLb
      end
    end
  end
  lbTb.height = cellHeight
  self.questionLbTb[questionIndex] = lbTb
  return cellHeight
end

function littleHelperQuestionDialog:updateCommit()
  if self.rewardGet == true then
    local itemLb = tolua.cast(self.commitItem:getChildByTag(11),"CCLabelTTF")
    itemLb:setString(getlocal("littleHelperNew_commited"))
    self.commitItem:setEnabled(false)
  else
    local allSelected = false
    if self.questionData and self.questionData.content then
      allSelected = true
      for i=1,SizeOfTable(self.questionData.content) do
        local id = self.questionData.content[i].id
        if self.selectedTb[id] == nil then
            allSelected = false
            do break end
        elseif type(self.selectedTb[id]) == "table" then
            local selected = false
            for j=1,SizeOfTable(self.selectedTb[id]) do
              if self.selectedTb[id][j] == 1 then
                selected = true
                break
              end
            end
            if selected == false then
              allSelected = false
              do break end
            end
        end
      end
    end
    self.commitItem:setEnabled(allSelected)
  end
end

function littleHelperQuestionDialog:tick()
  if self and self.cdLb then
    if base.serverTime < self.questionData.endTs then
      self.cdLb:setString(getlocal("costTime1",{G_getTimeStr(self.questionData.endTs - base.serverTime)}))
    else
      self.cdLb:setString(getlocal("activity_heartOfIron_over"))
    end
  end
end

function littleHelperQuestionDialog:addEditBox()
  local declarationStr= self.questionLb:getString()
  local maxLength = 300
  local lastStr2
  local function callBackHandler1(fn,eB,str,type)
      if self.questionId == nil or self.questionLb == nil then
        do return end
      end
      if type==1 then  --检测文本内容变化
        if str==nil then
          declarationStr=""
        else
          declarationStr=str
        end
        if G_utfstrlen(str or "")>maxLength then
          
        else
          lastStr2=str
        end
        self.questionLb:setString(declarationStr)
        self.selectedTb[self.questionId] = declarationStr
      elseif type==2 then --检测文本输入结束
        eB:setVisible(false)
        if G_utfstrlen(declarationStr or "")>maxLength or G_utfstrlen(str or "")>maxLength then
          declarationStr=lastStr2 or ""
          eB:setText(declarationStr)
          self.questionLb:setString(declarationStr)
          self.selectedTb[self.questionId] = declarationStr
        end
      end
  end
  local function tthandler()
    
  end
  local size1=CCSizeMake(G_VisibleSizeWidth-40,50)
  local xBox1=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler)
  self.declarationEditBox=CCEditBox:createForLua(size1,xBox1,nil,nil,callBackHandler1)
  self.declarationEditBox:setMaxLength(maxLength)
  
  self.declarationEditBox:setAnchorPoint(ccp(0,0))
  self.declarationEditBox:setPosition(ccp(20,self.panelLineBg:getPositionY()+10))

  self.declarationEditBox:setInputMode(CCEditBox.kEditBoxInputModeSingleLine)

  self.bgLayer:addChild(self.declarationEditBox)

  local xScale1,yScale1=G_getEditLabScale()
  self.declarationEditBox:setFont(self.questionLb.getFontName(self.questionLb),yScale1*self.questionLb.getFontSize(self.questionLb)/2)
  self.declarationEditBox:setText(declarationStr)
  self.declarationEditBox:setVisible(false)
  if self.declarationEditBox then
    self.declarationEditBox:setVisible(true)
  end

end

function littleHelperQuestionDialog:removeEditBox()
  self.questionLb = nil
  self.questionId = nil
  if self.declarationEditBox then
    self.declarationEditBox:removeAllChildrenWithCleanup(true)
    self.declarationEditBox:removeFromParentAndCleanup(true)
    self.declarationEditBox = nil
  end
end

--用户处理特殊需求,没有可以不写此方法
function littleHelperQuestionDialog:doUserHandler()
end

function littleHelperQuestionDialog:dispose()
  spriteController:removePlist("public/alienStone/alienStoneImage.plist")
  spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")

  spriteController:removePlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
  spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

  self.questionData = nil
  self.questionLbTb = nil
  self.selectedTb = nil
  self.sendItem = nil
  self.cdLb = nil
  self.rewardGet = nil
  self.questionIndex = nil--当前题目index
  self.questionLb = nil--当前简答题lb，输入用
  self.questionId = nil--当前简答题id，输入用
  self.tvHeight = nil
  self=nil
end
