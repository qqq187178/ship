BossBattleRewardDialog=smallDialog:new()

function BossBattleRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogHeight=400
	self.dialogWidth=550
    require "luascript/script/config/gameconfig/bossCfg"
	return nc
end

function BossBattleRewardDialog:create(layerNum)
    local sd=BossBattleRewardDialog:new()
    sd:init(layerNum,nameStr,uid,callback)
    return sd

end
function BossBattleRewardDialog:init(layerNum)
    self.isTouch=false
    self.isUseAmi=false
    self.layerNum = layerNum
    local function touchHandler()
    
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(550,650)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    
    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    
    local function close()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end 
      PlayEffect(audioCfg.mouseClick)
      return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local titleLb=GetTTFLabel(getlocal("award"),40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)

  self.des = {}
  self.desH = {}
  local koReward = bossCfg.attackHpreward
  if koReward then
  	local tip = ""
  	for k,v in pairs(koReward) do
  		if v then
  			local award = FormatItem(v)
  			local str = ""
		    if award and SizeOfTable(award)>0 then
		        for k,v in pairs(award) do
		            local nameStr=v.name
		            if v.type=="c" then
		                nameStr=getlocal(v.name,{v.num})
		            end
		            if k==SizeOfTable(award) then
		                str = str..nameStr .. " x" .. v.num
		            else
		                str = str..nameStr .. " x" .. v.num .. ","
		            end

		        end
		    end

  			if k==2 then
  				tip = tip..getlocal("BossBattle_BossPaotou",{str}).."\n"
  			elseif k==1 then
  				tip = tip..getlocal("BossBattle_commonPaotou",{str}).."\n"
  			end
  			print(".....tip",G_showRewardStr(award))
  		end
  	end
  	local desH1,des1 = self:getDes(tip,25)
  	table.insert(self.desH, desH1)
  	table.insert(self.des, des1)
  end

  local rankReward = bossCfg.rankReward
  if rankReward then
  	local rewardTip = ""
	for k,v in pairs(rankReward) do
	   rewardTip=rewardTip..self:getRankRewardStr(v).."\n"
	end
	local desH2,des2 = self:getDes(rewardTip,25)
  	table.insert(self.desH, desH2)
  	table.insert(self.des, des2)
  end

  local damageRewardTip = getlocal("BossBattle_damageReward")
  local desH3,des3 = self:getDes(damageRewardTip,25)
  table.insert(self.desH, desH3)
  table.insert(self.des, des3)

    local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  local height=0;
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(dialogBg:getContentSize().width-20,dialogBg:getContentSize().height-110),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  self.tv:setPosition(ccp(10,10))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(80)
  
  

end

function BossBattleRewardDialog:getRankRewardStr(reawrdCfg)
  local str = ""
  local awardStr=""
  local rank1
  local rank2
  for k,v in pairs(reawrdCfg) do
    if k =="range" then
      if v[1] and v[2]  then
        rank1 = v[1]
        rank2 = v[2]
      end
    elseif v then
      local award = FormatItem(v)
      for k,v in pairs(award) do
            local nameStr=v.name
            if v.type=="c" then
                nameStr=getlocal(v.name,{v.num})
            end
            if k==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v.num
            else
                awardStr = awardStr..nameStr .. " x" .. v.num .. ","
            end
        end
    end
  end
  if rank1 == rank2 then
    str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
  else
    str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
  end
  return str
end
function BossBattleRewardDialog:getDes(content,size)
  local showMsg=content or ""
  local width=self.bgLayer:getContentSize().width - 40
  local messageLabel=GetTTFLabelWrap(showMsg,size,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
  local height=messageLabel:getContentSize().height
  --messageLabel:setDimensions(CCSizeMake(width, height+50))
  return tonumber(height), messageLabel
end

function BossBattleRewardDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
     return 6
  elseif fn=="tableCellSizeForIndex" then
  	local cellHeight=50
  	if idx==0 or idx==2 or idx == 4 then
  		cellHeight=50
  	elseif idx==1 then
  		cellHeight=self.desH[1]+20
  	elseif idx==3 then
  		cellHeight = self.desH[2]+20
  	elseif idx==5 then
  		cellHeight = self.desH[3]+20
  	end
    tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,cellHeight)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local cellTitle = GetTTFLabelWrap("",27,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    cellTitle:setAnchorPoint(ccp(0,0.5))
    cellTitle:setPosition(10,25)
    cellTitle:setColor(G_ColorGreen)

 	if idx==0 then
 		cellTitle:setString(getlocal("BossBattle_destoryTitle"))
 		cell:addChild(cellTitle)
 	elseif idx ==2 then
 		cellTitle:setString(getlocal("BossBattle_rankTitle"))
 		cell:addChild(cellTitle)
 	elseif idx ==4 then
 		cellTitle:setString(getlocal("BossBattle_damageTitle"))
 		cell:addChild(cellTitle)
 	elseif idx==1 then
 		local descLb = self.des[1]
 		descLb:setAnchorPoint(ccp(0,0))
 		descLb:setPosition(10,10)
 		cell:addChild(descLb)
 	elseif idx==3 then
 		local descLb = self.des[2]
 		descLb:setAnchorPoint(ccp(0,0))
 		descLb:setPosition(10,10)
 		cell:addChild(descLb)
	elseif idx==5 then
		local descLb = self.des[3]
 		descLb:setAnchorPoint(ccp(0,0))
 		descLb:setPosition(10,10)
 		cell:addChild(descLb)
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


