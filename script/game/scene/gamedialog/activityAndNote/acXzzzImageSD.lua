-- 旋转指针 军装形象展示弹板
acXzzzImageSD=newSmallDialog:new()

function acXzzzImageSD:new(iid)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.iid = iid
	return nc
end

function acXzzzImageSD:initContent()
    -- G_ap("public/player/playerPhotoChange2")
    G_ap("public/acXzzz/acXzzzImages")
    G_ap("public/player/armyUniformEff")

    -- 背景
    local imgSp = G_addSp_noPlist(self.bgLayer, "public/acXzzz/ac_xzzz_bkg1.jpg", ccp(self.dialogWidth/2, self.dialogHeight - 50), {anchorCcp=ccp(0.5,1), childNum=1})

    -- 火光遮罩
    self:refreshShowContent()
end

function acXzzzImageSD:refreshShowContent()
    if self.imgLayer then
        self.imgLayer:removeFromParentAndCleanup(true)
        self.imgLayer = nil
    end
    self.imgLayer = CCLayer:create()
    self.imgLayer:setAnchorPoint(ccp(0,0))
    self.imgLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.imgLayer, 2)

    local showImgID = "i5"
    if self.iid then
        showImgID = self.iid
    end

    local function clickHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- G_showPlayerPhotoDialog(self.layerNum)
    end
    
    local imgSp = LuaCCSprite:createWithSpriteFrameName("armyUniform_image_"..showImgID.. ".png", clickHandler)
    imgSp:setAnchorPoint(ccp(0.5, 0))
    imgSp:setPosition(self.dialogWidth/2, 20)
    imgSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)

    if showImgID == "i15" then
        imgSp:setScale(0.8)
    end
    self.imgLayer:addChild(imgSp, 2)

    if showImgID == "i16" then
        G_addOneEff(imgSp, ccp(G_getW(imgSp)/2, G_getH(imgSp)/2+100), 9, "armyUnformEff_"..showImgID.."_", {isblend=false, startIdx=0, scale=2, delay=0.1, childNum=1})
    end

    local maskSp = G_addSp_noPlist(self.imgLayer, "public/acXzzz/ac_xzzz_bkg2.png", ccp(self.dialogWidth/2, 20), {anchorCcp=ccp(0.5,0), childNum=1})

    -- todo
    -- playerPhotoDialogNew:initPlayerArmy()

    -- 属性
    local imageList = armyUniformVoApi:getImageList()
    local infoData
    for k, v in pairs(imageList) do
        if v.iid == self.iid then
            infoData = v
            do break end
        end
    end
    local attrTb=infoData and infoData.attr or {}
    local attrLen=#attrTb
    if attrLen>0 then
        local sxBkg=G_addScale9Sp(self.imgLayer, ccp(self.dialogWidth/2, 20), "ac_xzzz_attBg.png", CCRect(265, 51, 2, 2), CCSizeMake(529, 105), {anchorCcp=ccp(0.5, 0), childNum=3} )
        local titelLb=G_addLb(sxBkg, ccp(G_getW(sxBkg)*0.5, G_getH(sxBkg)-15), getlocal("player_army_attr"), 18, {anchorCcp=ccp(0.5,0.5)})

        for i=1,attrLen do
            local cfg=armyUniformVoApi:getConfig("imageAttrList")[attrTb[i]]
            local name=getlocal("ship_name"..cfg.shipType).." "..getlocal("property_"..cfg.attr)
            local lbX = i%2 == 0 and 300 or 10
            local lbY = G_getH(sxBkg)-55-30*math.floor((i-1)/2)
            G_addWrapLb(sxBkg, ccp(lbX, lbY), name, G_getLS(18,16), 150, {anchorCcp=ccp(0,0.5)})
            local value=math.abs(cfg.value)<1 and (cfg.value*100).."%" or cfg.value
            local valueStr=cfg.value>0 and "+"..value or value
            local attLbX = i%2 == 0 and 455 or 170
            G_addLb(sxBkg, ccp(attLbX, lbY), valueStr, 20, {anchorCcp=ccp(0,0.5), fColor=cfg.value<0 and G_ColorRed or G_ColorGreenNew})
        end
    end
end

function acXzzzImageSD:dispose()
    -- G_rp("public/player/playerPhotoChange2")
    G_rp("public/acXzzz/acXzzzImages")
    G_rp("public/player/armyUniformEff")

    G_rj("public/acXzzz/ac_xzzz_bkg1.jpg")
    G_rj("public/acXzzz/ac_xzzz_bkg2.jpg")

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end