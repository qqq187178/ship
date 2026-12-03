gameOverTipDialog=commonDialog:new()

function gameOverTipDialog:new(note)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.note = note
    self.des = nil
    self.desH = nil
    self.rewardBtn=nil
    self.txtSize = 26
    return nc
end

--点击tab页签 idx:索引
function gameOverTipDialog:initTableView()
  local titleStr = G_getMsgByLanguage(self.note.title)  
  local h, title=self:getTitle(titleStr,30)
  local titleX = G_VisibleSizeWidth/2
  local titleY = G_VisibleSizeHeight - 70 - h
  title:setAnchorPoint(ccp(0.5, 0))
  title:setPosition(ccp(titleX, titleY))
  title:setColor(G_ColorYellowPro)
  self.bgLayer:addChild(title)

  local timeH, timeLabel = self:getTitle("", 26)
  local timeY = titleY - timeH
  timeLabel:setAnchorPoint(ccp(0.5, 0))
  timeLabel:setPosition(ccp(titleX, timeY))
  self.bgLayer:addChild(timeLabel)
  
  local msg = G_getMsgByLanguage(self.note.des)
  self.desH,self.des = self:getDes(msg)

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, timeY - 20))
  self.panelLineBg:setPosition(ccp(titleX, 10))

 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20, timeY - 40),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function gameOverTipDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
     local tmpSize=CCSizeMake(G_VisibleSizeWidth - 40,self.desH)
     return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local posY=self.desH-5
    for k,v in pairs(self.des) do
      local msgStr=v[1]
      local isUrl=v[2]
      if isUrl and isUrl==1 then
        local function jumpToHandler()
            local tmpTb={}
            tmpTb["action"]="openUrl"
            tmpTb["parms"]={}
            tmpTb["parms"]["url"]=msgStr
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
        end
        local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        contentLabel:setColor(G_ColorOrange2)
        local meunItem = CCMenuItemLabel:create(contentLabel)
        meunItem:setAnchorPoint(ccp(0,1))
        meunItem:registerScriptTapHandler(jumpToHandler)
        local menu = CCMenu:createWithItem(meunItem)
        menu:setTouchPriority(-(self.layerNum-1)*20-2)
        menu:setAnchorPoint(ccp(0,1))
        menu:setPosition(5,posY)
        cell:addChild(menu,2)
        posY=posY-meunItem:getContentSize().height
      else
        local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        contentLabel:setAnchorPoint(ccp(0,1))
        contentLabel:setPosition(ccp(5,posY))
        cell:addChild(contentLabel,2)
        posY=posY-contentLabel:getContentSize().height
        if msgStr == "kongbai" then
          contentLabel:setVisible(false)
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
   
  end
end

function gameOverTipDialog:getDes(content)
  local msg=content or ""
  local strLen=string.len(msg)
  local msgTb = {}
  while string.find(msg,"\\n")~=nil do
    local startIdx,endIdx=string.find(msg,"\\n")
    local endStr=""
    local firstStr=""
    if startIdx > 1 then
      firstStr = string.sub(msg,1,startIdx-1)
      table.insert(msgTb,firstStr)
    elseif startIdx == 1 then
      table.insert(msgTb,"kongbai")--空一行
    end

    if endIdx<strLen then
      endStr = string.sub(msg,endIdx+1)
    else
      endStr = ""
    end
    msg=endStr
    strLen = string.len(msg)
  end
  if msg and msg~="" then
    table.insert(msgTb,msg)
  end

  local messageTb={}
  for i=1,SizeOfTable(msgTb) do  
    local wz=msgTb[i]
    -- print("~~~~~~~~msgTb: ", wz)
    strLen=string.len(wz)
    while string.find(wz,"#(.-)#")~=nil do
      local startIdx,endIdx=string.find(wz,"#(.-)#")

      local firstStr=""
      local endStr=""
      if startIdx>1 then
        firstStr=string.sub(wz,1,startIdx-1)
      end
      if endIdx<strLen then
        endStr=string.sub(wz,endIdx+1)
      end
      if endIdx-startIdx>1 then
        local newKey=string.sub(wz,startIdx+1,endIdx-1)
        if firstStr and firstStr ~= "" then
          table.insert(messageTb,{firstStr,0})
        end
        table.insert(messageTb,{newKey,1})
      end
      wz=endStr
      strLen=string.len(wz)
    end
    if wz and wz~="" then
      table.insert(messageTb,{wz,0})
    end
  end

  local height1=0
  for k,v in pairs(messageTb) do
    local msgStr=v[1]
    local isUrl=v[2]
    -- print("~~~~~~~~messageTb: ", msgStr, isUrl)
    if isUrl and isUrl==1 then
      local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      local meunItem = CCMenuItemLabel:create(contentLabel)
      height1=height1+meunItem:getContentSize().height
    else
      local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      height1=height1+contentLabel:getContentSize().height
    end
  end
  return height1,messageTb
end

function gameOverTipDialog:getTitle(content, size)
  local showMsg=content or ""
  local width=G_VisibleSizeWidth - 20
  local messageLabel=GetTTFLabelWrap(showMsg,size,CCSizeMake(width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
  local height=messageLabel:getContentSize().height+20
  return height, messageLabel
end

function gameOverTipDialog:dispose()
  self.note = nil
  self.des = nil
  self.desH = nil
  self.rewardBtn=nil
  self.txtSize = nil
  self=nil
end





