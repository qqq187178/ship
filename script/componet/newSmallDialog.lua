-- 新版 通用小窗口模板
-- 需要使用新版小界面的，直接继承这个类，然后重写initContent()方法就行
-- 2021.6.25 create by liupengbo
newSmallDialog=smallDialog:new()

function newSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 590
    nc.layerNum = 4
    nc.parent = nil
    nc.closeCallBack = nil
    nc.titleStr = ""
    nc.dataTb = {}
    nc.blackTouchCloseBg = nil

    return nc
end

function newSmallDialog:removePlistOrJpg()

end

function newSmallDialog:dispose()

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self:removePlistOrJpg()
    -- 清楚其它需要回收处理的数据
    self:disposeOther()
end

-- 需要回收处理的数据，重新此方法就行了
function newSmallDialog:disposeOther() 

end

-- 关闭之前判断是否有回调处理
function newSmallDialog:closeNew()
    if self.closeCallBack then
        self.closeCallBack()
    end
    self:close()
end

function newSmallDialog:init(params)

    -- 初始化参数
    self:initParams(params)
    
    local bg = "newUI_bkg2.png"
    if self.bkg then
        bg = self.bkg
    end
    local bgRect = CCRect(268, 50, 1, 1)
    if self.bkgRect then
        bgRect = self.bkgRect
    end

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName(bg,bgRect,function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 2)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)

    if self.bottomDeco then -- 界面底下的装饰
        local decorationCfg = {
            Christmas2023={pic="Christmas2023Dec.png", topPic="Christmas2023Dec_top.png", pos=ccp(self.dialogWidth/2, 0), topPos=ccp(self.dialogWidth/2-10, self.dialogHeight+25), anchor=ccp(0.5, 0.25), anchorTop=ccp(0.5, 1), zorder=6}
        }
        if decorationCfg[self.bottomDeco] then
            G_addSp(self.bgLayer, decorationCfg[self.bottomDeco].pos, decorationCfg[self.bottomDeco].pic, {anchorCcp=decorationCfg[self.bottomDeco].anchor, childNum=decorationCfg[self.bottomDeco].zorder})
            G_addSp(self.bgLayer, decorationCfg[self.bottomDeco].topPos, decorationCfg[self.bottomDeco].topPic, {anchorCcp=decorationCfg[self.bottomDeco].anchorTop, childNum=decorationCfg[self.bottomDeco].zorder})
        end
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    local closeBtnPic = "newUI_closeBtn.png"
    if self.closeBtnPic then
        closeBtnPic = self.closeBtnPic
    end
    local closeBtnItem = GetButtonItem(closeBtnPic,closeBtnPic,closeBtnPic,close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
    self.closeBtnItem = closeBtnItem
    
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(- (self.layerNum - 1) * 20 - 9)
    self.closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(self.closeBtn)

    local titleLb = GetTTFLabel(self.titleStr, G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 22.5))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb, 1)
    self.titleLb = titleLb

    if self.showJpgBg then
        local jpgBgSp = CCSprite:createWithSpriteFrameName("newUI_bkg10.png")
        jpgBgSp:setAnchorPoint(ccp(0.5, 1))
        jpgBgSp:setPosition(self.dialogWidth/2,self.dialogHeight-55)
        self.bgLayer:addChild(jpgBgSp)
    end


    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight - 65))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    --遮罩层
    self.blackTouchCloseBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),params.noTouch and function()end or close)
    self.blackTouchCloseBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.blackTouchCloseBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.blackTouchCloseBg:setOpacity(180)
    if params and params.blackOpacity then
        self.blackTouchCloseBg:setOpacity(params.blackOpacity)
    end
    self.blackTouchCloseBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.blackTouchCloseBg,1)

    self:refreshContent()

    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    if self.addTableViewForbidSp == true then -- 添加屏蔽层 防止tableview未显示部分的触摸
        if self.tvForbidCfg then -- 需要配置坐标和触摸优先级 例如：{ {300,20}, 5} 300为顶部Y坐标 20为底部Y坐标 5为触摸优先级系数
            local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
            topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
            topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - self.tvForbidCfg[2])
            topForbidSp:setAnchorPoint(ccp(0.5, 0))
            topForbidSp:setPosition(G_VisibleSizeWidth/2,self.tvForbidCfg[1][1])
            topForbidSp:setVisible(false)
            self.bgLayer:addChild(topForbidSp)

            local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
            bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
            bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - self.tvForbidCfg[2])
            bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
            bottomForbidSp:setPosition(G_VisibleSizeWidth/2,self.tvForbidCfg[1][2])
            bottomForbidSp:setVisible(false)
            self.bgLayer:addChild(bottomForbidSp)
        end
    end

    self:show()
end

function newSmallDialog:checkLayerValid()
    if self.dialogLayer and tolua.isnull(self.dialogLayer) == true then
        return false
    end

    return true
end

-- 刷新内容
function newSmallDialog:refreshContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self:checkLayerValid() == false then
        do return end
    end

    if self.contentBg then
        self.contentBg:removeAllChildrenWithCleanup(true)
    end

    self:initContent()
end

-- 初始化内容，继承之后重写这个方法就行
function newSmallDialog:initContent()

end

-- 初始化成员变量
function newSmallDialog:initParams(params)
    if params then

        if params.width then
            self.dialogWidth = params.width
        end

        if params.height then
            self.dialogHeight = params.height
        end
            
        if params.layerNum then
            self.layerNum = params.layerNum
        end

        -- 关闭之前的回调处理
        if params.closeCallBack then
            self.closeCallBack = params.closeCallBack
        end

        if params.parent then
            self.parent = params.parent
        end

        -- 打开和关闭是否采用动画显示
        if params.isUseAmi then
            self.isUseAmi = params.isUseAmi
        end

        -- 关闭是否采用动画显示
        if params.closeUseAmi then
            self.closeUseAmi = params.closeUseAmi
        end

        if params.titleStr then
            self.titleStr = params.titleStr
        end

        if params.dataTb then -- 跳转到这个弹板时需要携带的数据
            self.dataTb = params.dataTb
        end

        if params.jpgBg then
            self.showJpgBg = params.jpgBg
        end

        if params.bkg then
            self.bkg = params.bkg
        end
        
        if params.bkgRect then
            self.bkgRect = params.bkgRect
        end

        -- 是否需要执行每秒tick
        if params.needRefresh == true then
            base:addNeedRefresh(self)
        end
    end
    self:initOtherParams(params)
end

-- 同步其它参数 重写此方法就行
function newSmallDialog:initOtherParams(params)
    
end
