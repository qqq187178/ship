-- 跨服军演 兑换小面板
bestMixerNewBuySD=newSmallDialog:new()

function bestMixerNewBuySD:new()
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function bestMixerNewBuySD:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local grayBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg.png",CCRect(9,9,2,2),function()end)
    grayBg:setContentSize(CCSizeMake(self.dialogWidth-20,210))
    grayBg:setAnchorPoint(ccp(0.5,1))
    grayBg:setPosition(bgWidth/2,bgHeight-15)
    self.contentBg:addChild(grayBg)

    local cellData = self.dataTb.cellData
    local item = FormatItem(cellData.getP)[1]

    if item then
        local itemNumLb
        local iconSp,iconSpScale,itemNumLb = G_addItem(grayBg, self.layerNum, ccp(20,grayBg:getContentSize().height-35), 80, item, {anchorCcp=ccp(0,1),touchNum=6})
        local itemName,itemDesc
        itemName = item.name
        itemDesc = getlocal(item.desc)

        local nameLb = G_addLb(grayBg, ccp(iconSp:getPositionX()+iconSp:getContentSize().width*iconSpScale+20,iconSp:getPositionY()), itemName, G_getLS(20,16), {anchorCcp=ccp(0,1)})
        G_addWrapLb(grayBg, ccp(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height*iconSpScale/2), itemDesc, G_getLS(20,16), grayBg:getContentSize().width-15-nameLb:getPositionX(), {anchorCcp=ccp(0,1)})
        
        local btnPic = "newUI_btn5.png"
        local btnStr = getlocal("code_gift")
        if self.dataTb.noneProp == true then
            btnPic = "newUI_btn6.png"
            btnStr = getlocal("rebelReactor_lb40")
        end

        local function confirm()
            if self.dataTb.handler then
                self.dataTb.handler()
            end
            self:close()
        end
        local btnItem = GetButtonItem6(btnPic,confirm,btnStr,G_getLS(20,16))
        btnItem:setAnchorPoint(ccp(0.5,0))
        btnItem:setPosition(bgWidth/2,15)

        local btnMenu = CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(btnMenu)

        local tabType = 1 -- 第一页购买
        if self.dataTb.noneProp == true then
            G_addLb(self.contentBg, ccp(btnItem:getPositionX(),btnItem:getPositionY()+btnItem:getContentSize().height+8), getlocal("newBestMixer_noneProp"), G_getLS(20,16), {anchorCcp=ccp(0.5,0),fColor=G_notOwnedColor})
        else
            local price = bestMixerNewVoApi:getBuyPrice(cellData.propTypeIdx, cellData)
            local coinSp = G_addSp(self.contentBg, ccp(btnItem:getPositionX(),btnItem:getPositionY()+btnItem:getContentSize().height+25), bestMixerNewVoApi:getCoinPic(tabType), {anchorCcp=ccp(1,0.5),scale=0.4})
            local coinNumLb = G_addLb(self.contentBg, ccp(btnItem:getPositionX(),coinSp:getPositionY()), price, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
            if bestMixerNewVoApi:getCoinNum() < price then
                coinNumLb:setColor(G_notOwnedColor)
                btnItem:setEnabled(false)
            end
        end
    end
end
