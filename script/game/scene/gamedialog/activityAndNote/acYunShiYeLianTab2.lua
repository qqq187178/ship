acYunShiYeLianTab2=commonDialog:new()

function acYunShiYeLianTab2:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acYunShiYeLianTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acYunShiYeLianTab2:updateUI()
	local acVo = acYunShiYeLianVoApi:getAcVo()
	if acVo ~= nil then
		if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
		  if self ~= nil then
		    self:close()
		  end
		elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
		  local recordPoint = self.tv:getRecordPoint()
		  self.tv:reloadData()
		  self.tv:recoverToRecordPoint(recordPoint)
		end
	end
end

function acYunShiYeLianTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end

function acYunShiYeLianTab2:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-190),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(10,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acYunShiYeLianTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acYunShiYeLianVoApi:getTaskCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,200)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,180))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20,10))
    cell:addChild(backSprie)

    local awardCfg = acYunShiYeLianVoApi:getRewardCfg(idx+1)
    
    local cellW = G_VisibleSizeWidth - 60
    local sy = backSprie:getContentSize().height-37
    local function nilFunc( ... )
    end
    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(30, 22, 1, 1),nilFunc)
    subTitleSp:setContentSize(CCSizeMake(380,44))
    subTitleSp:setAnchorPoint(ccp(0,0))
    subTitleSp:setPosition(ccp(20,sy))
    cell:addChild(subTitleSp)
    subTitleSp:setVisible(false)

    local cy = sy + subTitleSp:getContentSize().height*0.5
    local taskType = acYunShiYeLianVoApi:getTaskType(idx+1)
    local curN = acYunShiYeLianVoApi:getTaskPro(taskType)
    local maxN = acYunShiYeLianVoApi:getTaskMax(idx+1)
    local canReward = curN>=maxN
    local hadReward = curN==-1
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
        nameSize=20
    end
    local titleLabel = GetTTFLabel(titleStr,nameSize)
    titleLabel:setAnchorPoint(ccp(0,0.5))
    titleLabel:setPosition(ccp(35,cy))
    cell:addChild(titleLabel)    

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
          self:getReward(tag)
        end   
        self.rewardBtn=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",rewardHandler,idx + 1,getlocal("daily_scene_get"),G_getLS(22,18))
        self.rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(rewardMenu)
      else
        local function goHandler(tag,object)
          if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

            if taskType=="rd" or taskType=="ry" then
                if self.parent and self.parent.goTaskDialog then
                    self.parent:goTaskDialog()
                end
            else
                G_goToDialog(taskType,self.layerNum+1,true)
            end
          end
        end   
        self.goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goHandler,idx + 1,getlocal("activity_heartOfIron_goto"),G_getLS(22,18))
        self.goBtn:setAnchorPoint(ccp(0.5,0))
        local goMenu=CCMenu:createWithItem(self.goBtn)
        goMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        goMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(goMenu)
      end
    end

    local curRewardList = FormatItem(awardCfg,true)
    local rewardVd = self:initRewarListDialog(curRewardList,idx+1);
    rewardVd:setAnchorPoint(ccp(0,0))
    rewardVd:setPosition(ccp(20,20))
    cell:addChild(rewardVd)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acYunShiYeLianTab2:initRewarListDialog(curRewardList,index)
    local function touch()
        
    end
    local sw = 380
    local rewardBg = CCNode:create()
    -- local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(42, 26, 10, 10),touch)
    rewardBg:setContentSize(CCSizeMake(sw,110))
    -- rewardBg:setVisible(false)
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    -- self.layerNum=self.layerNum+1
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(sw-20,125),nil)
    -- tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)
    -- self.layerNum=self.layerNum+1
    return rewardBg
end

function acYunShiYeLianTab2:eventHandler2(handler,fn,idx,cel,curRewardList,index)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(110,120)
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
            local iconSize=90
            local iconSp,iconSl= G_getItemIcon(rewardItem,100,true,self.layerNum,showTip,nil,nil,nil,nil,nil,100)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(10,10))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp)
            -- iconSp:setScale(iconSize/iconSp:getContentSize().width)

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
function acYunShiYeLianTab2:getReward(idx)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRewardCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        if sData and sData.data and sData.data.yunshiyelian then
            acYunShiYeLianVoApi:updata(sData.data.yunshiyelian)
        end

        local cfg = acYunShiYeLianVoApi:getRewardCfg(idx)
        if cfg and cfg then
          local award=FormatItem(cfg,true)
          for k,v in pairs(award) do
            if award.type=="h" then
               heroVoApi:addSoul(v.key,v.num)
            else
               G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
            end
          end
          G_showRewardTip(award,true)
          -- acEasterGiftVoApi:afterGetReward(id)
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
      end
    end
    socketHelper:acYunShiYeLian("task",nil,nil,idx,getRewardCallback)
  end
end
