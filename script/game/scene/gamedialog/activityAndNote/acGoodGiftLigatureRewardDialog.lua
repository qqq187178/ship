acGoodGiftLigatureRewardDialog=newSmallDialog:new()

function acGoodGiftLigatureRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 360
	return nc
end

function acGoodGiftLigatureRewardDialog:initOtherParams(params)

end

function acGoodGiftLigatureRewardDialog:initContent()

    local mainBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(self.conW-12,self.conH-70), {anchorCcp=ccp(0.5,1), childNum=1})

    local state = acGoodGiftLigatureVoApi:checkTaskState(self.dataTb.index)
    local btn_title = state == 1 and getlocal("ac_zjzb_lb8") or getlocal("activity_wanshengjiedazuozhan_complete") 
 
    local function goBtnCallback1(x,y)
        if state == 1 then
            self:goBtnBack()
        end
        self:close()
    end
    if state == 3 then
        local okLabel=GetTTFLabel(getlocal("activity_wanshengjiedazuozhan_complete"),G_getLS(28,26))
        okLabel:setAnchorPoint(ccp(0.5,0.5))
        okLabel:setPosition(ccp(self.conW/2,50))
        self.bgLayer:addChild(okLabel)
    elseif state == 1 then
        local goBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,6,btn_title,22,7)
        goBtn:setAnchorPoint(ccp(0.5,0.5))
        local bigRewardMenu=CCMenu:createWithItem(goBtn)
        bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        bigRewardMenu:setPosition(ccp(self.conW/2,50))
        self.bgLayer:addChild(bigRewardMenu)
    end
    
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    local params = {[1] = vo.task[self.dataTb.index][1],[2] = self.dataTb.value,[3] = "hllx"}
    if params[1] > params[2] then
        params[1] = params[2]
    end
    if self.dataTb.type == "sz" then 
        params[4] = getlocal("alienArms_shipColor"..self.dataTb.quality)
        params[5] = getlocal("ac_hllx_ship_name"..self.dataTb.shipType)
    end
    local title = G_getTaskName(self.dataTb.type,params)
    local messageLabel=G_addWrapLb(self.bgLayer,ccp(self.conW/2, self.dialogHeight - 80),title,G_getLS(22,20),500,{anchorCcp=ccp(0.5, 0.5),lbType="center"})
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(self.conW/2, self.dialogHeight - 80))

    local function callBack(...)
        return self:eventHandler(...)
    end
   
    local rewarTb = FormatItem(self.dataTb.r,nil,true)
    local width = #rewarTb * 120
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(width,120),nil)
    self.tv:setAnchorPoint(ccp(0.5,0.5))
    local p1,p2 = self.tv:getAnchorPoint()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(self.conW/2 - width / 2,self.dialogHeight - 230))
    self.bgLayer:addChild(self.tv)
end

function acGoodGiftLigatureRewardDialog:eventHandler(handler,fn,idx,cel)
    local rewarTb = FormatItem(self.dataTb.r,nil,true)

    local size = CCSizeMake(120,120)
    if fn=="numberOfCellsInTableView" then
        if(next(self.dataTb.r)==nil)then
            return 0
        end
        return #rewarTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function rewardBack()
            -- body
        end

        local sprite = G_getItemIcon(rewarTb[idx+1], 100,true,self.layerNum + 1,rewardBack,nil,nil,nil,nil,true)
        sprite:setAnchorPoint(ccp(0,0))
        sprite:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(sprite)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acGoodGiftLigatureRewardDialog:goBtnBack()
    G_goToDialog(self.dataTb.type, self.layerNum,true)
end


function acGoodGiftLigatureRewardDialog:dispose()
   
end




