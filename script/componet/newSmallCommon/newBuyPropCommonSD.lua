-- 购买道具小面板 中间显示道具，下方文字描述，底部是确定和取消按钮
newBuyPropCommonSD=newSmallDialog:new()

function newBuyPropCommonSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    return nc
end

function newBuyPropCommonSD:initOtherParams(params)
    self.item = params.buyItem
    self.costItem = params.costItem
    self.confirmFunc = params.confirmFunc
end

-- 初始化内容，继承之后重写这个方法就行
function newBuyPropCommonSD:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local costNumMax = self.costItem.num
    local discountNumMax = self.sliderMax

    local itemPic = G_addItem(self.contentBg, self.layerNum, ccp(bgWidth/2,bgHeight-40), 100, self.item, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,1),isShowNum=true})
    -- G_addLb(self.contentBg, ccp(120,bgHeight-30), self.item.name, G_getLS(20,16), {anchorCcp=ccp(0,1)})

    local promptStr = getlocal("buyPropPrompt1",{self.costItem.num..G_getLS(""," ")..self.costItem.name, self.item.num, self.item.name})
    G_addWrapLb(self.contentBg, ccp(bgWidth/2, bgHeight - 180), promptStr, G_getLS(20,18), bgWidth-50, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1})

    local function comfirmHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.confirmFunc then
            self.confirmFunc()
        end
        self:closeNew()
    end
    local comfirmItem = GetButtonItem6("newUI_btn5.png",comfirmHandler,getlocal("confirm"),G_getLS(20,16))
    comfirmItem:setPosition(bgWidth/4,45)

    local function cancleHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    local cancleItem = GetButtonItem6("newUI_btn4.png",cancleHandler,getlocal("cancel"),G_getLS(20,16))
    cancleItem:setPosition(bgWidth*3/4,45)

    local btnMenu = CCMenu:createWithItem(comfirmItem)
    btnMenu:addChild(cancleItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(btnMenu)
end
