G_UI_Btn4="newUI_btn4.png"
G_UI_Btn5="newUI_btn5.png"

G_troopsFSize=22 --按钮字号
G_troopsBtnY=35 --出征界面底部按钮坐标
G_troopsBtnY2=50 --出征界面底部按钮坐标
G_textFSize = G_getLS(22, 20) --出征界面底部文字大小
G_textY = G_is5x(150,G_troopsBtnY+50) --出征界面底部文字位置


-- self.signBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, formationHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6, childNum=5})

-- 返回新版ui小对话框的基本图，地图，标题，关闭
function G_getSmallDialogBase(bw, bh, titleStr, closeFun, layerNum, touchNum)
	local dialogLayer = CCLayer:create()
    dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    dialogLayer:setBSwallowsTouches(true)
    sceneGame:addChild(dialogLayer, layerNum)
    dialogLayer:setPosition(ccp(0, 0))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(dialogLayer))
    dialogLayer:addChild(touchDialogBg, 1)

	local bgLayer=G_addScale9Sp(dialogLayer, G_getC(dialogLayer), "troops_panelBkg.png", CCRect(1,52,1,1), CCSizeMake(bw,bh), {anchorCcp=ccp(0.5,0.5), touchNum=2, childNum=2} )
	G_addLb(bgLayer, ccp(G_getW(bgLayer)*0.5, G_getH(bgLayer)-23), getlocal(titleStr), 23, {anchorCcp=ccp(0.5,0.5)})
    G_addBtn(bgLayer, layerNum, ccp(G_getW(bgLayer)-2, G_getH(bgLayer)-4), nil, "troops_quit.png", "troops_quit.png", closeFun, {anchorCcp=ccp(1,1), touchNum=touchNum})

    local mh=(G_SH-bh)*0.5
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_SW,mh))
    topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0, 1))
    topForbidSp:setPosition(0,G_SH)
    topForbidSp:setVisible(false)
    dialogLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_SW,mh))
    bottomForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0, 0))
    bottomForbidSp:setPosition(0,0)
    bottomForbidSp:setVisible(false)
    dialogLayer:addChild(bottomForbidSp)

    return bgLayer,dialogLayer,topForbidSp,bottomForbidSp
end

function G_GetSlider(parent, layerNum, touchNum, posTb, maxNum, oneNum, changeFun, pTb)
    local minNum=1
    local costLb = GetTTFLabel(FormatNumber(minNum), 20)
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if costLb then
            costLb:setString(FormatNumber(count))
        end
        if changeFun then
        	changeFun(handler,object)
        end
    end
    local bgPic = "newUI_proBkg.png"
    local barPic = "newUI_pro.png"
    local scaleX = 1
    local scaleY = 1
    local multiNum = 1
    if pTb then
        if pTb.bgPic then
            bgPic = pTb.bgPic
        end
    
        if pTb.barPic then
            barPic = pTb.barPic
        end

        if pTb.scaleX then
            scaleX = pTb.scaleX
        end

        if pTb.scaleY then
            scaleX = pTb.scaleY
        end

        if pTb.multiNum then
            multiNum = pTb.multiNum
        end
    end

    local spBg =CCSprite:createWithSpriteFrameName(bgPic);
    local spPr =CCSprite:createWithSpriteFrameName(barPic);
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(layerNum-1)*20-touchNum);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(minNum);
    slider:setPosition(posTb)
    parent:addChild(slider,2)

    slider:setScaleX(scaleX)
    slider:setScaleY(scaleY)

    local function touchAdd()
        slider:setValue((slider:getValue()+1*multiNum));
    end
      
    local function touchMinus()
        if (slider:getValue()-1*multiNum)>0 then
            slider:setValue((slider:getValue()-1*multiNum));
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width*scaleX
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-20,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    parent:addChild(minusSp,10)
    minusSp:setTouchPriority(-(layerNum-1)*20-touchNum-1);

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+20,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    parent:addChild(addSp,10)
    addSp:setTouchPriority(-(layerNum-1)*20-touchNum-1);

    local bgSp = CCSprite:createWithSpriteFrameName("newUI_numBkg.png");
    bgSp:setAnchorPoint(ccp(1,0.5));
    bgSp:setPosition(G_getPx(minusSp)-G_getW(minusSp)-20,dy);
    parent:addChild(bgSp,10);
    
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(G_getW(bgSp)*0.5, G_getH(bgSp)*0.5)

    return slider,costLb,bgSp
end





