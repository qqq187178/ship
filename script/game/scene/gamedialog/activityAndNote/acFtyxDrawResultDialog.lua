acFtyxDrawResultDialog=newSmallDialog:new()

function acFtyxDrawResultDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acFtyxDrawResultDialog:initOtherParams(params)
    self.type = params.type
end

function acFtyxDrawResultDialog:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)

    local mask=CCLayerColor:create(ccc4(0,0,0,120))
    self.bgLayer:addChild(mask)

    self.VoApi = acFtyxVoApi
    if self.type and self.type == "jjry" then
        self.VoApi = acJjryVoApi
    end

    local reawrdLayer = CCLayer:create()
    reawrdLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:addChild(reawrdLayer,2)

    -- local title1 = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 240),"ac_ftyx_draw_title.png",{anchorCcp = ccp(0.5,1)})
    local title1 = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_SH - 240),"ac_ftyx_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW, 290),{anchorCcp = ccp(0.5,1)})
    
    -- local title2 = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 550),"ac_ftyx_draw_title.png",{anchorCcp = ccp(0.5,1)})
    local title2 = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_SH - 550),"ac_ftyx_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW, 290),{anchorCcp = ccp(0.5,1)})
    
    local label1 = G_addLb(title1,ccp(G_getW(title1) / 2,G_getH(title1) - 18),getlocal("ac_bsky_get_title"),22,{anchorCcp = ccp(0.5,1)})
    local label2 = G_addLb(title2,ccp(G_getW(title2) / 2,G_getH(title2) - 18),getlocal("ac_ftyx_lucky_reward_title"),22,{anchorCcp = ccp(0.5,1)})

    local width = 80
    local offsetX = 115
    local offsetY = 375
    local midX = 27.5
    local midY = 25
    local x, y 
    for index, value in ipairs(self.dataTb) do
        local rd = FormatItem(value[1], nil, true)
        local icon,iconScale = G_getItemIcon(rd[1],width,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-20)
        local j = index
        if index > 5 then
            j = index - 5
        end
        local yIndex = math.ceil(index / 5)
        x = (j - 1) * (width + midX) + offsetX
        y = G_SH - (yIndex - 1) * (width + midY) - offsetY
        icon:setPosition(ccp(x,y))
        reawrdLayer:addChild(icon)

        local numLb=GetTTFLabel("x"..FormatNumber(rd[1].num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        local luckyIndex = 1
        local luckyPos = {
            [1] = ccp(x,y - 280),
            [2] = ccp(x - 22 ,y - 302),
            [3] = ccp(x + 22 ,y - 302)
        }
        local luckyData
        if self.type and self.type == "jjry" then
            luckyData = self.VoApi:splitLuckyData(value[2].jjry)
        else
            luckyData = self.VoApi:splitLuckyData(value[2].ftyx)
        end
        for key, value in pairs(luckyData) do
            local str = "ac_ftyx_" .. value ..".png"
            if self.type and self.type == "jjry" then
                str = "ac_jjry_" .. value ..".png"
            end
            local sp = G_addSp(reawrdLayer,luckyPos[luckyIndex],str,{anchorCcp = ccp(0.5,0.5),scale = 0.4})
            luckyIndex = luckyIndex + 1
        end
    end
end


function acFtyxDrawResultDialog:dispose()
   
end




