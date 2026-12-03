repairShipDisDialog=commonDialog:new()

function repairShipDisDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function repairShipDisDialog:initBg()
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bgSp =CCSprite:create("public/acAnniversary_Bigbg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bgSp:setAnchorPoint(ccp(0.5,1))
	bgSp:setScaleY((G_VisibleSizeHeight-82)/bgSp:getContentSize().height)
	bgSp:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-80))
	self.bgLayer:addChild(bgSp)
end

function repairShipDisDialog:doUserHandler()
	local subStr = {getlocal("activity_timeLabel"),getlocal("activity_contentLabel"),getlocal("activity_ruleLabel")}
	local contentFont = 20
	local leftStartX_titleBg = 20
	local leftStartX_titleLb = 40
	local leftStartX_content = 60
	local area1,area2 = 30,15--area1 内容与标题之间的间隔，area2 内容与内容之间的间隔
	local bgAndLbTb = {}
	for i=1,3 do
		local subTitleBg=CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
	    subTitleBg:setAnchorPoint(ccp(0,0.5))
	    self.bgLayer:addChild(subTitleBg,1)

	    local subTitleLb = GetTTFLabel(subStr[i],20)
		subTitleLb:setAnchorPoint(ccp(0,0.5))
		self.bgLayer:addChild(subTitleLb,2)

		table.insert(bgAndLbTb,{subTitleBg,subTitleLb})
	end

	local posY = G_VisibleSizeHeight - 150

	local bgH = bgAndLbTb[1][1]:getContentSize().height/2
    
	bgAndLbTb[1][1]:setPosition(ccp(leftStartX_titleBg,posY))
	bgAndLbTb[1][2]:setPosition(ccp(leftStartX_titleLb,posY))

    posY = posY - bgH - area1

	local timeLb=GetTTFLabel(repairShipDisVoApi:getTimeStr(),contentFont)
	timeLb:setAnchorPoint(ccp(0,0.5))
	timeLb:setPosition(ccp(leftStartX_content,posY - timeLb:getContentSize().height/2))
	self.bgLayer:addChild(timeLb)
	timeLb:setColor(G_weakWarningColor)

	posY = posY - timeLb:getContentSize().height - area1 - bgH

	bgAndLbTb[2][1]:setPosition(ccp(leftStartX_titleBg,posY))
	bgAndLbTb[2][2]:setPosition(ccp(leftStartX_titleLb,posY))

    posY = posY - bgH - area1

    for j=1,2 do
    	local disStr
    	if j == 1 then
    		disStr = repairShipDisVoApi:getGemDis()
    	else
    		disStr = repairShipDisVoApi:getGoldDis()
    	end
    	if disStr then
    		disStr = tonumber(disStr) * 10
    	end

       	local contentLb=GetTTFLabelWrap(getlocal("repairShipDis_content"..j,{disStr}),contentFont,CCSizeMake(G_VisibleSizeWidth-leftStartX_content,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    contentLb:setAnchorPoint(ccp(0,0.5))
	    contentLb:setPosition(leftStartX_content,posY - contentLb:getContentSize().height/2)
	    self.bgLayer:addChild(contentLb)
	    contentLb:setColor(G_subTitleColor)

	    posY = posY - contentLb:getContentSize().height
	    if j ~= 2 then
		    posY = posY - area2
		end
    end 

    posY = posY - area1 - bgH

	bgAndLbTb[3][1]:setPosition(ccp(leftStartX_titleBg,posY))
	bgAndLbTb[3][2]:setPosition(ccp(leftStartX_titleLb,posY))

	posY = posY - bgH - area1

    for r=1,2 do
    	local str
    	if r == 1 then
    		str = getlocal("repairShipDis_rule"..r,{repairShipDisVoApi:getLvLimit()})
    	else
    		str = getlocal("repairShipDis_rule"..r)
    	end

       	local ruleLb=GetTTFLabelWrap(str,contentFont,CCSizeMake(G_VisibleSizeWidth-leftStartX_content,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    ruleLb:setAnchorPoint(ccp(0,0.5))
	    ruleLb:setPosition(leftStartX_content,posY - ruleLb:getContentSize().height/2)
	    self.bgLayer:addChild(ruleLb)
	    ruleLb:setColor(G_subTitleColor)

	    if r ~= 2 then
		    posY = posY - ruleLb:getContentSize().height - area2
		end
    end
end

function repairShipDisDialog:initTableView()
	-- body
	--这里设置空函数，父类中的initTableView中的相关代码就不会执行了
end



function repairShipDisDialog:tick()
end

function repairShipDisDialog:dispose()
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary_Bigbg.jpg")
end