acRewardTaskTab1=commonDialog:new()

function acRewardTaskTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acRewardTaskTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.isUpdata = false
    self.maskSpList = {}
    self:initView()
    return self.bgLayer
end

function acRewardTaskTab1:initView()
    self.posY=G_VisibleSizeHeight - 180
    self:initInfo()
    self:initMid()
    self:initSroll()
    self:updateUI()
end

function acRewardTaskTab1:initInfo()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/acArmorStrengTitleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, self.posY))
    self.bgLayer:addChild(backSprie)

    local bs=LuaCCScale9Sprite:createWithSpriteFrameName("acRewardTaskBkg.png",CCRect(50,26,2,2),function()end)
    bs:setContentSize(CCSizeMake(G_VisibleSizeWidth,backSprie:getContentSize().height))
    bs:setOpacity(0)
    bs:setAnchorPoint(ccp(0.5,1))
    bs:setPosition(ccp(G_VisibleSizeWidth/2, self.posY))
    bs:setTouchPriority(-(self.layerNum-1)*20-4)
    bs:setIsSallow(true)
    self.bgLayer:addChild(bs)

    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height-5

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale(backSprie:getContentSize().width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(backSprie:getContentSize().width/2,0))
    backSprie:addChild(lineSp)

    local titleW = backSprie:getContentSize().width
    local titileH = backSprie:getContentSize().height
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW * 0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acRewardTaskVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.5, titileH - 50)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-60,80),getlocal("ac_rewardTask_desc_tab1"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(30, titileH-165))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local labelTab={"",getlocal("ac_rewardTask_tab1_info5"),"\n",getlocal("ac_rewardTask_tab1_info4"),"\n",getlocal("ac_rewardTask_tab1_info3",{acRewardTaskVoApi:getAcVo().maxRN}),"\n",getlocal("ac_rewardTask_tab1_info2"),"\n",getlocal("ac_rewardTask_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acRewardTaskTab1:initMid()
    self.xsLab=GetTTFLabel(getlocal("ac_rewardTask_tab1_lab1",{999}),25)
    self.xsLab:setAnchorPoint(ccp(1, 1))
    self.xsLab:setPosition(ccp(G_VisibleSizeWidth-30, self.posY))
    self.xsLab:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.xsLab)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acRewardTaskBkg.png",CCRect(50,26,2,2),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,100))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,self.xsLab:getPositionY()-self.xsLab:getContentSize().height-5))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
    backSprie:setIsSallow(true)
    self.bgLayer:addChild(backSprie)

    local ax=0.5
    if G_isLongLanguage() then
        ax=0.35
    end
    local tLb=GetTTFLabel(getlocal("ac_rewardTask_tab1_lab2"),28)
    tLb:setAnchorPoint(ccp(0.5, 1))
    tLb:setPosition(ccp(backSprie:getContentSize().width*ax, backSprie:getContentSize().height-10))
    tLb:setColor(G_ColorYellowPro)
    backSprie:addChild(tLb)

    self.rnLb=GetTTFLabel(getlocal("ac_rewardTask_tab1_lab3",{999}),25)
    self.rnLb:setAnchorPoint(ccp(0.5, 0))
    self.rnLb:setPosition(ccp(tLb:getPositionX(), 10))
    backSprie:addChild(self.rnLb)

    local function refreshHandler()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xuanshangtask then
                acRewardTaskVoApi:updata(sData.data.xuanshangtask)
                self:updateUI(true)
            end
        end

        local function callFun()
            socketHelper:rewardtask_resettask(realSwitchSubTab)
        end

        local acVo=acRewardTaskVoApi:getAcVo()
        local hasDraw=false
        for k,v in pairs(acVo.taskTb) do
            if v.s==1 or v.s==2 then
                hasDraw=true
            end
        end
        if hasDraw==true then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_rewardTask_tab1_resh"),nil,self.layerNum+1,nil,nil)
        else
            callFun()
        end
    end
    local rbtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",refreshHandler,2,getlocal("activity_nationalDay_tab1_centerBtnLab"),25)
    rbtn:setAnchorPoint(ccp(1,0.5))
    rbtn:setScale(0.8)
    self.rbtn=rbtn
    local refreshMenu=CCMenu:createWithItem(rbtn);
    refreshMenu:setTouchPriority(-(self.layerNum-1)*20-4);
    refreshMenu:setPosition(ccp(backSprie:getContentSize().width-20, backSprie:getContentSize().height*0.5))
    backSprie:addChild(refreshMenu)

    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height-5

    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(20, 20, 10, 10),function()end)
    -- backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.posY))
    -- backSprie:setAnchorPoint(ccp(0.5,1))
    -- backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
    -- backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 180))
    -- self.bgLayer:addChild(backSprie)
end

function acRewardTaskTab1:initSroll()  
    local function callBack(...)
       return self:eventHandler(...)
    end

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,self.posY-80),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(10,70))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)

    self.allLb=GetTTFLabel(getlocal("ac_rewardTask_tab1_lab4",{999}),25)
    self.allLb:setAnchorPoint(ccp(0.5, 0))
    self.allLb:setPosition(ccp(G_VisibleSizeWidth*0.5, 35))
    self.allLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.allLb)
end

function acRewardTaskTab1:updateUI(noReq)
    local function refreshFun()
        local acVo=acRewardTaskVoApi:getAcVo()
        local xsNum=acVo.curSJ
        local rnNum=acVo.maxRN-acVo.curRN
        local allNum=acVo.allN
        if self.xsLab then
            self.xsLab:setString(getlocal("ac_rewardTask_tab1_lab1",{xsNum}))
        end
        if self.rnLb then
            self.rnLb:setString(getlocal("ac_rewardTask_tab1_lab3",{rnNum}))
        end
        if self.allLb then
            self.allLb:setString(getlocal("ac_rewardTask_tab1_lab4",{allNum}))
        end
        if self.rbtn then
                if rnNum>0 then
                self.rbtn:setEnabled(true)
            else
                self.rbtn:setEnabled(false)
            end
        end
        
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    local function callHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xuanshangtask then
            acRewardTaskVoApi:updata(sData.data.xuanshangtask)
            refreshFun()
        end
    end
    if noReq then
        refreshFun()
    else
        socketHelper:rewardtask_reqData(callHandler)
    end
end

function acRewardTaskTab1:eventHandler(handler,fn,idx,cel)
  local acVo=acRewardTaskVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.taskTb)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,200)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(20, 20, 10, 10),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,180))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20,10))
    cell:addChild(backSprie)
    
    local cellW = G_VisibleSizeWidth - 60
    local sy = backSprie:getContentSize().height-50
    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(30, 22, 1, 1),function()end)
    subTitleSp:setContentSize(CCSizeMake(380,44))
    subTitleSp:setAnchorPoint(ccp(0,0))
    subTitleSp:setPosition(ccp(20,sy))
    backSprie:addChild(subTitleSp)
    subTitleSp:setVisible(false)

    local taskData=acVo.taskTb[idx+1]
    local taskIdx=taskData.index
    local cfg=acVo.taskList[taskIdx]
    local awardCfg = cfg.reward
    local cy = sy + subTitleSp:getContentSize().height*0.5
    local taskType = cfg.taskType or "gb"
    local taskSJNum=cfg.xsgold
    local curN = taskData.n
    local maxN = cfg.num
    local canReward = taskData.s==2
    local hadReward = taskData.s==3--1未完成 2可领取 3已领取
    local curnum = curN
    if curnum < 0 then
        curnum = maxN
    end
    local titleStr=getlocal("activity_chunjiepansheng_" .. taskType .. "_title",{curnum,maxN})
    if taskType=="gb" then
        titleStr=titleStr.."/"..maxN..getlocal("gem")
    end

    local nameSize=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        nameSize=18
    end
    local titleLabel = GetTTFLabel(titleStr,nameSize)
    titleLabel:setAnchorPoint(ccp(0,0.5))
    titleLabel:setPosition(ccp(25,cy))
    backSprie:addChild(titleLabel) 

    local xsLb = GetTTFLabel(getlocal("ac_rewardTask_tab1_lab1",{taskSJNum}),nameSize)
    xsLb:setAnchorPoint(ccp(1,0.5))
    xsLb:setColor(G_ColorYellow)
    xsLb:setPosition(ccp(backSprie:getContentSize().width-10,cy))
    backSprie:addChild(xsLb)    

    local bgLine = CCSprite:createWithSpriteFrameName("newLetterBgline.png")
    backSprie:addChild(bgLine,2)
    bgLine:setScaleX((backSprie:getContentSize().width - 20)/bgLine:getContentSize().width)
    bgLine:setPosition(ccp(backSprie:getContentSize().width/2, backSprie:getContentSize().height-50))

    local endY = 20
    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
      backSprie:addChild(rightIcon)
    else
      if canReward == true then 
        local function rewardHandler(tag,object)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          else
            return false
          end
          PlayEffect(audioCfg.mouseClick)
          self:getReward(idx,taskIdx,taskType)
        end   
        self.rewardBtn=GetButtonItem("TaskBtnGet.png","TaskBtnGet_Down.png","TaskBtnGet_Down.png",rewardHandler,idx + 1,nil,nil)
        self.rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(rewardMenu)
      else
        local function goHandler(tag,object)
          if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

            if taskType=="rd" or taskType=="ry" then
                if self.parent and self.parent.goTaskDialog then
                    self.parent:goTaskDialog()
                end
            else
                G_goToDialog(taskType,self.layerNum,true)
            end
          end
        end   
        self.goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goHandler,idx + 1,getlocal("activity_heartOfIron_goto"),25)
        self.goBtn:setAnchorPoint(ccp(0.5,0))
        local goMenu=CCMenu:createWithItem(self.goBtn)
        goMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        goMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(goMenu)
      end
    end

    local curRewardList = FormatItem(awardCfg,true)
    local rewardVd = self:initRewarListDialog(curRewardList,idx+1);
    rewardVd:setAnchorPoint(ccp(0,0))
    rewardVd:setPosition(ccp(10,20))
    backSprie:addChild(rewardVd)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acRewardTaskTab1:initRewarListDialog(curRewardList,index)
    local function touch()
        
    end
    local sw = 380
    local rewardBg = CCNode:create()
    rewardBg:setContentSize(CCSizeMake(sw,110))
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(sw-20,125),nil)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)
    return rewardBg
end

function acRewardTaskTab1:eventHandler2(handler,fn,idx,cel,curRewardList,index)
    local iconSize=100
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(iconSize+10,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function showTip()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  return true
                else
                  return false
                end
            end
            
            local iconSp,iconSl= G_getItemIcon(rewardItem,iconSize,true,self.layerNum,showTip,nil,nil,nil,nil,nil,100)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(10,10))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setScale(0.8)
            cell:addChild(iconSp)
           
            local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),20)
            numLb:setPosition(ccp(iconSp:getContentSize().width-8,4));
            numLb:setAnchorPoint(ccp(1,0));
            numLb:setScale(1/iconSl*1.2)
            iconSp:addChild(numLb)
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

--领取奖励
function acRewardTaskTab1:getReward(tag, idx,taskType)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRewardCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        local acVo=acRewardTaskVoApi:getAcVo()
        local taskData=acVo.taskTb[tag+1]
        local taskIdx=taskData.index
        local cfg=acVo.taskList[taskIdx]
        local award = FormatItem(cfg.reward,true)
          for k,v in pairs(award) do
            if award.type=="h" then
               heroVoApi:addSoul(v.key,v.num)
            else
               G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
            end
          end
          G_showRewardTip(award,true)
          if sData.data.xuanshangtask then
                acRewardTaskVoApi:updata(sData.data.xuanshangtask)
            end
          self:updateUI(true)
        
      end
    end
    socketHelper:rewardtask_getreward(idx,taskType,getRewardCallback)
  end
end

function acRewardTaskTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end