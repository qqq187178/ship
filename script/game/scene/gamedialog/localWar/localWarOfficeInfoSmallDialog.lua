localWarOfficeInfoSmallDialog=newSmallDialog:new()

function localWarOfficeInfoSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=536
	self.dialogHeight=G_getLS(550,660)

	-- self.parent=parent
	-- self.cityID=1
	return nc
end

function localWarOfficeInfoSmallDialog:initOtherParams(params)
    if params then
        if params.officeId then
            self.officeId = params.officeId
        end
        if params.index then
            self.index = params.index
        end
    end
end

function localWarOfficeInfoSmallDialog:initContent()
	if self.officeId==nil then
		do return end
	end

	local cfg=localWarCfg.jobs[self.officeId]
	local pic=cfg.pic
	local buffTab=cfg.buff

	local officeBg=CCSprite:createWithSpriteFrameName("localwar_heroHead.png")
	local bgScale = 120/(officeBg:getContentSize().width)
	officeBg:setPosition(ccp(86,self.dialogHeight-160))
	officeBg:setScale(bgScale)
	self.contentBg:addChild(officeBg)
	-- officeBg:setOpacity(0)

	local officeSp
	local spScale = 1
	local playerInfo=localWarVoApi:getOfficeByType(self.officeId,self.index)
    if playerInfo and playerInfo[5] then
        officeSp=playerVoApi:getPhotoContainer(playerInfo[5], playerInfo[6], playerInfo[7])
        if officeSp~=nil then
	        spScale = 120/(officeSp:getContentSize().width)
	    end
    else
        officeSp=CCSprite:createWithSpriteFrameName(pic)
    end
    if officeSp~=nil and officeBg~=nil then
    	officeSp:setPosition(ccp(officeBg:getContentSize().width/2,officeBg:getContentSize().height/2-4))
    	officeSp:setScale(spScale)
		officeBg:addChild(officeSp,1)
    end
	
	local lbTab={}
	local officerName=getlocal("alliance_info_content")
    
    if playerInfo and playerInfo[2] then
        playerName=playerInfo[2]
    end
	if playerInfo and SizeOfTable(playerInfo)>0 then
		officerName=playerInfo[2]
		local level=playerInfo[3] or 1
		local fight=playerInfo[4] or 0
		local lb1={getlocal("world_war_level",{level}),G_t5,ccp(0,0.5),ccp(160,self.dialogHeight-165),self.contentBg,1,nil,CCSize(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter}
		local lb2={getlocal("world_war_power",{FormatNumber(fight)}),G_t5,ccp(0,0.5),ccp(160,self.dialogHeight-205),self.contentBg,1,nil,CCSize(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter}
		table.insert(lbTab,lb1)
		table.insert(lbTab,lb2)
	end
	-- officerName="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
	local lb={officerName,G_t5,ccp(0,0.5),ccp(160,self.dialogHeight-115),self.contentBg,1,nil,CCSize(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter}
	table.insert(lbTab,lb)

	for k,v in pairs(lbTab) do
		local key,size,anchorPoint,position,parent,zOrder,color,dimensions,hAlignment,vAlignment=v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10]
		local lb=GetAllTTFLabel(key,size,anchorPoint,position,parent,zOrder,color,dimensions,hAlignment,vAlignment)
	end
	

	
	local buffPosY=self.dialogHeight-266
	if buffTab then
		for k,v in pairs(buffTab) do
			if v and localWarCfg.buff[v] then
				local buffStr=localWarVoApi:getBuffStr(v)
				-- buffStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
				if buffStr and buffStr~="" then
					local buffLb=GetTTFLabelWrap(buffStr,G_getLS(20,18),CCSizeMake(self.dialogWidth-70,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				    buffLb:setAnchorPoint(ccp(0,0.5))
					-- buffLb:setColor(G_ColorGreen)
					self.contentBg:addChild(buffLb,2)
					buffLb:setPosition(ccp(35,buffPosY))
					local cellSp = G_addScale9Sp(self.contentBg, ccp(20,buffPosY), "localWarNew_officeSxBkg.png", CCRect(20, 20, 1, 1), CCSizeMake(self.dialogWidth-40,math.max(G_getH(buffLb)+10, 46)), {anchorCcp=ccp(0,0.5), childNum=1})

					buffPosY=buffPosY-G_getH(cellSp)-10
				end
			end
		end
	end


 --    local function touchDialog()
 --        PlayEffect(audioCfg.mouseClick)
 --        self:close()
 --    end
	-- --遮罩层
	-- local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
	-- touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	-- local rect=CCSizeMake(640,G_VisibleSizeHeight)
	-- touchDialogBg:setContentSize(rect)
	-- touchDialogBg:setOpacity(180)
	-- touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	-- self.dialogLayer:addChild(touchDialogBg,1)
		
	-- sceneGame:addChild(self.dialogLayer,self.layerNum)
	-- self.dialogLayer:setPosition(ccp(0,0))

end



