acBundleSmallDialog=smallDialog:new()
function acBundleSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.data = acBundleVoApi:getAcDataAndPosTb()
    G_ap("boatImage/mainUi/cmdLvInfoSmallDialog/cmdLvInfoSmallDialog")
    return nc
end

function acBundleSmallDialog:init(layerNum,acData)
    local size = CCSizeMake(570,550)
    self.size = size
    self.isTouch=true
    self.isUseAmi=true


    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-10), getlocal("tactical_getWay"), G_getLS(22,16), {anchorCcp=ccp(0.5,1)})

    G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-70), getlocal("ac_cnd21_getway"), G_getLS(20,14), 500,{anchorCcp=ccp(0.5,0.5),fColor=G_tabTitleColorSelected,lbType="center"})

    local grayBg = LuaCCScale9Sprite:createWithSpriteFrameName("yh_taskDialog_cell.png",CCRect(10, 10, 1, 1),function ()end);
    grayBg:setContentSize(CCSizeMake(G_getW(self.bgLayer)-30,G_getH(self.bgLayer)-120))
    grayBg:setAnchorPoint(ccp(0.5,1))
    grayBg:setPosition(ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-95))
    self.bgLayer:addChild(grayBg)


    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    ----------------活动入口--------------------
    self.iconPosTb={
        ccp(G_getW(self.bgLayer)/2-145,G_getH(self.bgLayer)-180),
        ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-180),
        ccp(G_getW(self.bgLayer)/2+145,G_getH(self.bgLayer)-180),
        ccp(G_getW(self.bgLayer)/2-120-80,G_getH(self.bgLayer)-80-260),
        ccp(G_getW(self.bgLayer)/2-70,G_getH(self.bgLayer)-80-260),
        ccp(G_getW(self.bgLayer)/2+70,G_getH(self.bgLayer)-80-260),
        ccp(G_getW(self.bgLayer)/2+120+80,G_getH(self.bgLayer)-80-260),

    }

    for k, v in pairs(self.data) do
        for m, n in pairs(acData) do
            if n == v.key then
                local cellData = v
                local acVo = activityVoApi:getActivityVo(cellData.key)
                local voApi = activityVoApi:getVoApiByType(cellData.key)

                local function enterIconFun()
                    G_closeAllSmallDialog()
                    G_closeAllCommonDialog()
                    acBundleVoApi:enterIconFun(cellData,closeCallFunc,acVo,voApi,layerNum)
                end

                local enterIcon = G_addSp(self.bgLayer, self.iconPosTb[m], cellData.icon, {anchorCcp=ccp(0.5,0.5),layerNum=layerNum+1,touchNum=9,callFun=enterIconFun,scale=0.7})
                local acLable = G_addWrapLb(enterIcon, ccp(G_getW(enterIcon)/2,70), getlocal(cellData.name), G_getLS(22/0.8,18/0.8), 200,{anchorCcp=ccp(0.5,1),lbType="center"})

                -- if acBundleVoApi:acCanReward(cellData) == true then
                --     G_addSp(enterIcon, ccp(G_getW(enterIcon),G_getH(enterIcon)), "newNumBg.png", {anchorCcp=ccp(0.5,0.5)})
                -- end
            end
        end
    end
    ----------------活动入口--------------------
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acBundleSmallDialog:dispose()
    G_rp("boatImage/mainUi/cmdLvInfoSmallDialog/cmdLvInfoSmallDialog")
    self = nil
end