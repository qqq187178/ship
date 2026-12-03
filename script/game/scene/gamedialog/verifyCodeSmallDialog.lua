
-- 请求超次数 输入验证码界面
verifyCodeSmallDialog=smallDialog:new()
function verifyCodeSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 400
    nc.dialogHeight = 400

    return nc
end

function verifyCodeSmallDialog:init(layerNum,parent,needTb)

    self.layerNum=layerNum
    self.needTb = needTb
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(self.needTb[2],G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:refreshContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function verifyCodeSmallDialog:refreshContent()

    self:setVeriImgNum(0)

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-15-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    self.veriImageNum = 0
    local width ,height = bgWidth, bgHeight
    if self.needTb[3] then

        local function removeVeriImgData(newImgPath)
            if self.veriImage then
                CCTextureCache:sharedTextureCache():removeTextureForKey(newImgPath)
                self.veriImage:removeFromParentAndCleanup(true)
                self.veriImage = nil
            end
        end 

        local function getNewVeriImg(newImgPath)
            removeVeriImgData(newImgPath)
            local veriImage = CCSprite:create(newImgPath)
            veriImage:setPosition(width * 0.5, height - 70 )
            veriImage:setScale(2)
            self.bgLayer:addChild(veriImage)
            self.veriImage = veriImage
        end

        if self.needTb[4] then
            self.needTb[4] = false
            getNewVeriImg(self.needTb[3])
        end

        local numPos = ccp(width * 0.5,height * 0.5 - 15)

        local veriNum=GetTTFLabel(" ",30)
        veriNum:setPosition(numPos)
        self.blackBg:addChild(veriNum,10)
        veriNum:setString(tostring(self:getVeriImgNum()))

        local xBox = LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),function () end)

        local function inPutCallBack(newNum)
            self:setVeriImgNum(newNum)
        end
        local editXBox =  G_editBoxWithNumberShow(self.blackBg, 5, numPos, xBox, CCSizeMake(110,45), 0, 9999, self:getVeriImgNum(), veriNum, inPutCallBack, true)
        
        local function tthandler2()
            PlayEffect(audioCfg.mouseClick)
            if editXBox then
                editXBox:setVisible(true)
            end
        end
        
        local xBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler2)
        xBoxBg:setPosition(numPos)
        xBoxBg:setContentSize(CCSizeMake(110,45))
        xBoxBg:setTouchPriority(-(self.layerNum-1)*20-4)
        self.blackBg:addChild(xBoxBg)

        local function veriSocketHandle()
            if base.verifyCoolingEndTs and tonumber(base.verifyCoolingEndTs) >= tonumber(base.serverTime) then
                G_showCoolingTimeTip(-201)
                do return end
            end

            local imgPath = self.needTb[3]
            local veriTipTb = {getlocal("veriSuccessStr"),getlocal("verifailureStr")}
            local willVeriNum = tostring(self:getVeriImgNum())
            if tonumber(willVeriNum) and #willVeriNum < 4 then
                willVeriNum = "0000"
            end
            local httpURL = "http://" .. base.serverIp .. "/tank-server/public/index.php/api/verifica/checkcode"
            local requestParams = { uid = playerVoApi:getUid(), zoneid = base.curZoneID, code = willVeriNum }
            local function httpCallBack(sData)
                if sData and sData.ret == 0 then
                    veriType = 1
                    removeVeriImgData(imgPath)
                    G_showTipsDialog(veriTipTb[veriType],nil,self.layerNum + 1)
                    base.veriIsTrue = nil
                    self:close()
                elseif sData.data and sData.data.img then
                    veriType = 2
                    local imgData = string.gsub(sData.data.img,'\r\n','')
                    local deCodeData = ZZBase64:decode(imgData)
                    local file = io.open(imgPath,"w")
                    file:write(deCodeData)
                    file:close()
                    getNewVeriImg(imgPath)
                    G_showTipsDialog(veriTipTb[veriType],nil,self.layerNum + 1)
                end
            end
            G_veriHttpRequest(httpURL, requestParams, httpCallBack)
        end
        G_addBtn(self.blackBg, self.layerNum, ccp(width * 0.5 ,50), getlocal("veriStr"), "ac_common_btn7.png", "ac_common_btn8.png", veriSocketHandle, {anchorCcp=ccp(0.5,0.5)})
    end
end

function verifyCodeSmallDialog:getVeriImgNum( )
    return self.veriImageNum or 0
end
function verifyCodeSmallDialog:setVeriImgNum(newNum)
    if newNum then
        self.veriImageNum = newNum
    end
end

function verifyCodeSmallDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




