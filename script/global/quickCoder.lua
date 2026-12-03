--整理常用组件，精简为一个方法
--通过精简的组件方法，整合常用的结构，界面为一个方法
--所有方法都会返回所有实例

-- G_addScale9Sp(self.dialogLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(6, 6,1,1), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,0), layerNum=layerNum, touchNum=1} )


-- local function closeFun()
--     PlayEffect(audioCfg.mouseClick)    
--     return self:close()
-- end
-- G_addBtn(self.bgLayer, layerNum, ccp(self.thisW-12, self.thisH-12), getlocal("cancel"), "newUI_closeBtn.png", "newUI_closeBtn.png", closeFun, {anchorCcp=ccp(1,1)})
Screen = {zero = ccp(0, 0), center = ccp(G_SW * 0.5, G_SH * 0.5), size = CCSizeMake(G_SW, G_SH)}
Anchor = {
    LowerCenter = ccp(0.5, 0),
    LowerLeft = ccp(0, 0),
    LowerRight = ccp(1, 0),
    MiddleCenter = ccp(0.5, 0.5),
    MiddleLeft = ccp(0, 0.5),
    MiddleRight = ccp(1, 0.5),
    UpperCenter = ccp(0.5, 1),
    UpperLeft = ccp(0, 1),
    UpperRight = ccp(1, 1),
}




-- 添加内容背景
function G_addContent(parent,titleStr,posTb,size)
    local sp1=G_addScale9Sp(parent, posTb, "newUI_bkg9.png", CCRect(14,14,1,1), size, {anchorCcp=ccp(0,1), childNum=0} )
    local sp2=G_addSp(sp1, ccp(G_getW(sp1)*0.5,G_getH(sp1)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), titleStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
end

function G_addFlickerPlist()
    G_ap("public/yellowFlicker",1)
    G_ap("public/purpleFlicker",1)
    G_ap("public/blueFilcker",1)
end

function G_removeFlickerPlist()
    G_rp("public/yellowFlicker",1)
    G_rp("public/purpleFlicker",1)
    G_rp("public/blueFilcker",1)
end

function G_formatItemS(data)
    local resultTb = {}
    local tempTb = {}
    for k, v in pairs(data) do
        for m, n in pairs(v) do
            local tempParam = {}
            tempParam[m] = n
            table.insert(tempTb, tempParam)
        end
        resultTb[k] = tempTb
    end
    return resultTb
end

-- 加载plist，引用计数原理封装，适用于局部加载
function G_ap(path, type, isH)
    local tStr=type==1 and ".png" or ".pvr.ccz"
    if isH then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        spriteController:addPlist(path..".plist")
        spriteController:addTexture(path..tStr)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    else
        spriteController:addPlist(path..".plist")
        spriteController:addTexture(path..tStr)
    end
    if G_curPlatName() == "0" then
        print("spriteController add plist", path)
    end
end

-- 移除plist，引用计数原理封装
function G_rp(path, type)
    local tStr=type==1 and ".png" or ".pvr.ccz"
    spriteController:removePlist(path..".plist")
    spriteController:removeTexture(path..tStr)
    if G_curPlatName() == "0" then
        print("spriteController remove plist", path)
    end
end

-- 添加jpg图片，引用计数原理封装
function G_aj(path)
    spriteController:addTexture(path)
end

-- 移除jpg图片，引用计数原理封装
function G_rj(path)
    spriteController:removeTexture(path)
end

-- 直接加载plist，适用于全局加载不需要释放的plist
function G_addPlist(path, pType)
    local texturePath = path .. (pType == 1 and ".png" or ".pvr.ccz")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(path .. ".plist", texturePath)
end

-- 直接在缓存中移除plist与相对应的材质集
function G_removePlist(path, pType)
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(path .. ".plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey(path .. (pType == 1 and ".png" or ".pvr.ccz"))
end

-- 拼接文本用
function G_getXW(lb)
    return G_getPx(lb)+G_getW(lb)+8
end

function G_getS(sp)
    return sp:getScale()
end

function G_getW(sp,real)
    return sp:getContentSize().width * (real == true and sp:getScaleX() or 1)
end

function G_getH(sp,real)
    return sp:getContentSize().height * (real == true and sp:getScaleY() or 1)
end

function G_getA(sp, ans)
    return sp:setAnchorPoint(ans)
end

function G_setP(sp, pos)
    return sp:setPosition(pos)
end

function G_setPx(sp, sx)
    return sp:setPositionX(sx)
end

function G_setPy(sp, sy)
    return sp:setPositionY(sy)
end

function G_getP(sp)
    return ccp(sp:getPositionX(), sp:getPositionY())
end

function G_getPx(sp)
    return sp:getPositionX()
end

function G_setA(sp, ans)
    return sp:setAnchorPoint(ans)
end

function G_getPy(sp)
    return sp:getPositionY()
end

function G_getC(sp, sx, sy)
    local w=G_getW(sp)
    local h=G_getH(sp)
    local sx=sx and sx or 0
    local sy=sy and sy or 0
    return ccp(w*0.5+sx, h*0.5+sy)
end

function G_getCx(sp)
    return sp:getContentSize().width*0.5
end

function G_getCy(sp)
    return sp:getContentSize().height*0.5
end

function G_getAfterPx(sp)
    return G_getPx(sp)+G_getW(sp)
end

function G_getLayer()
    return CCLayer:create()
end

function G_getRect(x, y, w, h)
    return CCRect(x, y, w, h)
end

function G_getBatchNode(pngPath)
    return CCSpriteBatchNode:create(pngPath)
end

-- 添加 说明i按钮
-- G_addInfoBtn(bkg, layerNum, ccp(1,1), 3, "ac_info")
function G_addInfoBtn(parent, layerNum, posTb, lbNum, lbStr, ptb)
    ptb = ptb or {}
    local touchNum=ptb.touchNum or 5 -- 响应事件层级
    local anchorCcp=ptb.anchorCcp or ccp(0.5,0.5) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local paramTb=ptb.paramTb
    local vStr=ptb.vStr or ""
    local scale=ptb.scale or 1
    local isRich=ptb.isRich or nil
    local btnPic = ptb.btnPic or "new_info_btn.png"
    local btnPicDown = ptb.btnPicDown or "new_info_btn_down.png"
    local strKeyTb = ptb.strKeyTb or nil -- 用于处理旧的那些可以复用的文字
    local otherClickHandler = ptb.clickHandler
    local sbv = ptb.sbv
    local labelCanScroll = ptb.labelCanScroll or nil
    local titleStr = ptb.titleStr

    if lbNum==nil or lbNum==0 then
        return 
    end
    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={}
        for i=lbNum,1,-1 do
            table.insert(tabStr,"\n")
            if strKeyTb and strKeyTb[i] then
                table.insert(tabStr,getlocal(strKeyTb[i],paramTb and paramTb[i] or {},sbv and sbv[i] or {}))
            else
                table.insert(tabStr,getlocal(lbStr..i..vStr,paramTb and paramTb[i] or {},sbv and sbv[i] or {}))
            end
        end
        table.insert(tabStr,"\n")
        if labelCanScroll == true then
            for i=#tabStr,1,-1 do
                if G_checkIsSameString(tabStr[i], "\n") == true then
                    table.remove(tabStr,i)
                end
            end
            tipShowSmallDialog:showStrInfo(layerNum+1,true,true,nil,titleStr or getlocal("ac_hdsg_helpInfo"),G_reverseTable(tabStr),nil,G_getLS(22,18))
        else
            local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,G_getLS(22,18),nil,nil,nil,isRich)
            sceneGame:addChild(dialogLayer,layerNum+1)
            dialogLayer:setPosition(ccp(0,0))
        end
    end
    local btnItem=GetButtonItem(btnPic,btnPicDown,btnPicDown,otherClickHandler or touch,nil,nil,0)
    btnItem:setAnchorPoint(anchorCcp)
    btnItem:setScale(scale)
    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-touchNum)
    btnMenu:setPosition(posTb)
    parent:addChild(btnMenu,childNum)

    return btnItem,btnMenu
end

-- 添加可滚动文本
-- G_addLabelView(bkg, layerNum, ccp(10, 5), CCSizeMake(20,60), getlocal("ok"))
function G_addLabelView(parent, layerNum, posTb, sizeMake, contentStr, ptb)
    ptb = ptb or {}
    local lbType=ptb.lbType or "left" -- 文本显示类型
    local touchNum=ptb.touchNum or 5 -- 响应事件层级
    local anchorCcp=ptb.anchorCcp or ccp(0,0) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local fontsize=ptb.fontsize or 22-- 加载层级
    local fColor=ptb.fColor or G_textColor
    local verticalTextAlignment = ptb.verticalTextAlignment

    if lbType=="left" then
        alignmentType=kCCTextAlignmentLeft
    elseif lbType=="center" then
        alignmentType=kCCTextAlignmentCenter
    elseif lbType=="right" then
        alignmentType=kCCTextAlignmentRight
    end
    -- print(contentStr)
    local desLabel,lb = G_LabelTableView(sizeMake,contentStr,fontsize,alignmentType,fColor,nil,verticalTextAlignment)
    desLabel:setTableViewTouchPriority(-(layerNum-1)*20-touchNum)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(anchorCcp)
    desLabel:setPosition(posTb)
    parent:addChild(desLabel,childNum)

    if lb then
        lb:setColor(fColor)
    end

    return desLabel,lb
end

-- 添加活动时间显示
function G_addAcTime(parent, st, et, posTb, ptb)
    ptb = ptb or {}
    local type=ptb.type or 0 -- 0只有时间 1两行（文字+时间） 2领奖时间 3一行（文字+时间）4一行（文字+时间）(只有一个实例)
    local anchorCcp=ptb.anchorCcp or ccp(0.5,1) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local fsize=ptb.fsize or G_getLS(24,18)-- 文字大小
    local fColor=ptb.fColor or G_ColorYellowPro-- 文字颜色
    local showStr=ptb.showStr

    local timeLb1
    local timeLb2
    local timeStr=""
    local posTb = posTb or ccp(parent:getContentSize().width*0.5, parent:getContentSize().height -10)
    if type==0 then
        timeStr=activityVoApi:getActivityTimeStr(st, et)
        timeLb1 = G_addLb(parent, posTb, timeStr, fsize, {anchorCcp=anchorCcp, fColor=G_ColorYellow,childNum=childNum})
    elseif type==1 then
        timeLb1 = G_addLb(parent, posTb, getlocal("activity_timeLabel"), fsize, {anchorCcp=anchorCcp, fColor=fColor,childNum=childNum})
        posTb.y=posTb.y-25
        timeStr=activityVoApi:getActivityTimeStr(st, et)
        timeLb2 = G_addLb(parent, posTb, timeStr, fsize, {anchorCcp=anchorCcp, fColor=fColor,childNum=childNum})
    elseif type==2 then
        timeLb1 = G_addLb(parent, posTb, getlocal("ac_wsjkh_time_lb3"), fsize, {anchorCcp=anchorCcp, fColor=fColor,childNum=childNum})
        posTb.y=posTb.y-25
        timeStr=activityVoApi:getActivityTimeStr(st, et)
        timeLb2 = G_addLb(parent, posTb, timeStr, fsize, {anchorCcp=anchorCcp, fColor=G_ColorYellow,childNum=childNum})
    elseif type==3 then
        timeLb1 = G_addLb(parent, posTb, getlocal("activity_timeLabel"), fsize, {anchorCcp=ccp(0,0.5), fColor=fColor,childNum=childNum})
        posTb.x=posTb.x+timeLb1:getContentSize().width+5
        timeStr=activityVoApi:getActivityTimeStr(st, et)
        timeLb2 = G_addLb(parent, posTb, timeStr, fsize, {anchorCcp=ccp(0,0.5), fColor=fColor,childNum=childNum})
    elseif type==4 then
        timeStr=activityVoApi:getActivityTimeStr(st, et)
        timeLb1 = G_addLb(parent, posTb, getlocal("activity_timeLabel")..":"..timeStr, fsize, {anchorCcp=anchorCcp, fColor=fColor,childNum=childNum})
    elseif type==5 then
        timeLb1 = G_addLb(parent, posTb, showStr, fsize, {anchorCcp=ccp(0,0.5), fColor=fColor,childNum=childNum})
        posTb.x=posTb.x+timeLb1:getContentSize().width+5
        timeStr=activityVoApi:getActivityTimeStr(st, et)
        timeLb2 = G_addLb(parent, posTb, timeStr, fsize, {anchorCcp=ccp(0,0.5), fColor=fColor,childNum=childNum})
    end

    return timeLb1,timeLb2
end

-- 添加九宫格图片
-- G_addScale9Sp(bkg, ccp(10, 160), "ac_Bkg2.png", CCRect(50,40,1,1), CCSizeMake(20, 150) )
function G_addScale9Sp(parent, posTb, pic, rect, sizeMake, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local layerNum=ptb.layerNum or nil -- 
    local callFun=ptb.callFun or function()end
    local touchNum=ptb.touchNum or 3 -- 响应事件层级
    local opacity=ptb.opacity or 255
    local tag=ptb.tag or 0

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName(pic,rect,callFun)
    backSprie:setAnchorPoint(anchorCcp)
    backSprie:setContentSize(sizeMake)
    backSprie:setPosition(posTb)
    backSprie:setOpacity(opacity)
    backSprie:setTag(tag)
    parent:addChild(backSprie, childNum)

    if layerNum then
        backSprie:setTouchPriority(-(layerNum - 1) * 20 - touchNum)
    end

    if ptb.priority then
        backSprie:setTouchPriority(ptb.priority)
    end
    return backSprie
end

function G_addSp_noTouch(parent, posTb, pic, ptb)
    ptb = ptb or {}
    ptb.noTouch = true
    return G_addSp(parent, posTb, pic, ptb)
end

function G_addSp2(parent, posTb, pic, ptb)
    if ptb.callFun==nil then
        ptb.noTouch=true
    end
    return G_addSp(parent, posTb, pic, ptb)
end

-- 添加图片
-- G_addSp(self.bgLayer, ccp(100,y) "blueBg.png", ccp(0,0.5))
function G_addSp(parent, posTb, pic, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local zorder = ptb.zorder or nil
    local layerNum=ptb.layerNum or nil -- 
    local callFun=ptb.callFun or function()end
    local touchNum=ptb.touchNum or 3 -- 响应事件层级
    local opacity=ptb.opacity or 255
    local scale=ptb.scale or 1
    local scaleX=ptb.scaleX or nil
    local scaleY=ptb.scaleY or nil
    local tag=ptb.tag or 0
    local isOneOne=ptb.isOneOne
    local isGray=ptb.isGray
    local noTouch=ptb.noTouch or nil
    local flipX=ptb.flipX or nil
    local flipY=ptb.flipY or nil

    local sp
    if isGray == true then
        sp = GraySprite:createWithSpriteFrameName(pic)
    else
        if noTouch == true then
            sp = CCSprite:createWithSpriteFrameName(pic)
        else
            sp = LuaCCSprite:createWithSpriteFrameName(pic,callFun)
        end
    end
    sp:setAnchorPoint(anchorCcp)
    sp:setPosition(posTb)
    sp:setOpacity(opacity)
    sp:setScale(scale)
    if scaleX then
        sp:setScaleX(scaleX)
    end
    if scaleY then
        sp:setScaleY(scaleY)
    end
    sp:setTag(tag)
    if zorder then
        childNum = zorder
    end
    parent:addChild(sp,childNum)

    if flipX ~= nil then
        sp:setFlipX(flipX)
    end

    if flipY ~= nil then
        sp:setFlipY(flipY)
    end

    if isOneOne then
        local frame,animation
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_ONE
        blendFunc.dst=GL_ONE
        sp:setBlendFunc(blendFunc)
    end

    if layerNum and isGray ~= true then
        if noTouch ~= true then
            sp:setTouchPriority(-(layerNum - 1) * 20 - touchNum)
        end
    end
    return sp
end


-- 添加Label
-- G_addLb(self.bgLayer, ccp(1,1), "0", 22)
function G_addLb(parent, posTb, str, fsize, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0.5) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local fColor=ptb.fColor or nil
    local tag=ptb.tag or nil
    local scale=ptb.scale or 1
    local boldFlag=ptb.boldFlag or nil

    local lb = GetTTFLabel(str,fsize,boldFlag)
    lb:setAnchorPoint(anchorCcp)
    lb:setPosition(posTb)
    
    if ptb.zorder then
        childNum = ptb.zorder
    end
    parent:addChild(lb, childNum)

    lb:setScale(scale)
    if fColor then
        lb:setColor(fColor)
    end

    if tag then
        lb:setTag(tag)
    end

    return lb
end

-- 添加wrapLabel
-- G_addWrapLb(bkg1, ccp(150,titleH*0.5), getlocal("ac_xrqd_lab1"), nil, 400)
function G_addWrapLb(parent, posTb, str, fsize, width, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0.5) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local fColor=ptb.fColor or nil
    local lbType=ptb.lbType or "left"
    local isBold=ptb.isBold == true and "Helvetica-Bold" or nil
    local lbTypeV=ptb.lbTypeV or "top"
    local tag=ptb.tag or nil

    local alignmentType,alignmentType2
    if lbType=="left" then
        alignmentType=kCCTextAlignmentLeft
    elseif lbType=="center" then
        alignmentType=kCCTextAlignmentCenter
    elseif lbType=="right" then
        alignmentType=kCCTextAlignmentRight
    end
    if lbTypeV=="top" then
        alignmentType2=kCCVerticalTextAlignmentTop
    elseif lbTypeV=="center" then
        alignmentType2=kCCVerticalTextAlignmentCenter
    elseif lbTypeV=="bottom" then
        alignmentType2=kCCVerticalTextAlignmentBottom
    end

    if ptb.hAlignment then
        alignmentType = ptb.hAlignment
    end
    if ptb.vAlignment then
        alignmentType2 = ptb.vAlignment
    end

    local wLb = GetTTFLabelWrap(str,fsize,CCSizeMake(width,0),alignmentType,alignmentType2,isBold)
    wLb:setAnchorPoint(anchorCcp)
    wLb:setPosition(posTb)
    parent:addChild(wLb, childNum)

    if tag ~= nil then
        wLb:setTag(tag)
    end

    if fColor then
        wLb:setColor(fColor)
    end

    return wLb
end

--添加图标
function G_addItem(parent, layerNum, posTb, iconW, rd, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0.5) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local isShowNum=ptb.isShowNum or false
    local isShowNum_lhlj=ptb.isShowNum_lhlj or false
    local islhlj = ptb.islhlj or false
    local isNoBg=ptb.isNoBg and ptb.isNoBg==true and 1 or nil
    local tag=ptb.tag
    local callFun=ptb.callFun
    local isShowTip=ptb.isShowTip==nil and true or false
    local touchNum=ptb.touchNum or 2 -- 响应事件层级
    local showFdj=ptb.showFdj
    local isBold=ptb.isBold --加粗
    local showNumStr=ptb.showNumStr
    local numSize=ptb.numSize or 22
    local lbColor=ptb.lbColor
    local isHideInfoPanelNum=ptb.isHideInfoPanelNum
    local isHideHasNum=ptb.isHideHasNum
    local numLbPos=ptb.numLbPos
    local addDesc=ptb.addDesc
    local numTag = ptb.numTag
    local param = {}
    if ptb.boxLv then
        param.boxLv = ptb.boxLv --军团宝箱的等级
    end

    local icon,scale,iconBg=G_getItemIcon(rd,iconW,isShowTip,layerNum,callFun,nil,addDesc,nil,tag,nil,nil,nil,isHideInfoPanelNum,nil,isNoBg,isHideHasNum,param)
    icon:setAnchorPoint(anchorCcp)
    icon:setPosition(posTb)
    parent:addChild(icon,childNum)
    if tag then
        icon:setTag(tag)
    end

    if layerNum then
        icon:setTouchPriority(-(layerNum-1)*20-touchNum)
    end

    local numLabel
    if isShowNum then
        local num=rd.num
        if type(num) == "number" and num>9999 then
            num=FormatNumber(num)
        end
        numLabel=GetTTFLabel(showNumStr and showNumStr or "x"..num, numSize/scale, isBold)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(numLbPos or ccp(icon:getContentSize().width-5,5))
        if numTag then
            numLabel:setTag(numTag)
        end
        icon:addChild(numLabel)
        if lbColor then
            numLabel:setColor(lbColor)
        end
    end

    if showFdj then
        local function xCallFun()
            if callFun then
                callFun(tag)
            end
            return true
        end
        -- G_showPropDetail2(rd.key,icon,nil,xCallFun,layerNum,88,0)
        if rd.type == "p" then
            G_showPropDetail2(rd.key,icon,nil,xCallFun,layerNum,88,-326,nil,-(layerNum-1)*20-(touchNum+1))
        end
    end

    if islhlj and rd.type ~= "tr" or isShowNum_lhlj==true then
        local numBg = CCSprite:createWithSpriteFrameName("ac_item_num_bkg_lhlj.png")
        numBg:setAnchorPoint(ccp(1,0))
        numBg:setPosition(G_getW(icon), 0)
        -- numBg:setScale(1/scale)
        icon:addChild(numBg, 2)

        local itemNum = (rd.num or 0)
        if ptb.formatNum == true then
            itemNum = FormatNumber(itemNum)
        end
        numLabel = GetTTFLabel(ptb.showNumStr and ptb.showNumStr or itemNum, (ptb.fontSize or 18) / scale, ptb.isBold)
        numLabel:setAnchorPoint(ccp(1, 0.5))
        numLabel:setPosition(G_getW(numBg)-2, G_getH(numBg)/2)
        if lbColor then
            numLabel:setColor(lbColor)
        end
        numBg:addChild(numLabel)
    end

    return icon,scale,numLabel,iconBg
end

-- 添加滚动面板组件
-- G_addTv(self.bgLayer, ccp(0,20), layerNum, CCSizeMake(0, 20), callFun, cellH, len)
function G_addTv(parent, posTb, layerNum, sizeMake, callFun, moveFun, cellH, len, ptb)
    ptb = ptb or {}
    local childNum=ptb.childNum or 1-- 加载层级
    local getCellHFun=ptb.getCellHFun--动态获取cellH
    local getLenFun=ptb.getLenFun --动态获取tv数量
    local noBound=ptb.noBound or false --取消弹回
    local touchNum=ptb.touchNum or 3 -- 响应事件层级
    
    local function callBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return getLenFun and getLenFun() or len
        elseif fn=="tableCellSizeForIndex" then
            if getCellHFun then
                cellH=getCellHFun(idx)
            end
            return  CCSizeMake(G_VisibleSizeWidth,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if getCellHFun then
                cellH=getCellHFun(idx)
            end
            callFun(cell, idx, cellH)

            return cell
        elseif fn=="ccTouchBegan" then
            moveFun(false)
            return true
        elseif fn=="ccTouchMoved" then
            moveFun(true)
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd = LuaEventHandler:createHandler(callBack)
    local tv = LuaCCTableView:createWithEventHandler(hd, sizeMake, nil)
    tv:setAnchorPoint(ccp(0, 0))
    tv:setPosition(posTb)
    parent:addChild(tv,childNum)

    if layerNum then
        if noBound == false then
            tv:setMaxDisToBottomOrTop(120)
        else
            tv:setMaxDisToBottomOrTop(0)
        end
        tv:setTableViewTouchPriority(-(layerNum - 1) * 20 - touchNum)
    end

    return tv
end

function G_addTv2(parent, posTb, layerNum, sizeMake, callFun, moveFun, cellH, len, ptb)
    ptb = ptb or {}
    local childNum=ptb.childNum or 1-- 加载层级
    local getCellHFun=ptb.getCellHFun--动态获取cellH
    local getLenFun=ptb.getLenFun --动态获取tv数量
    local touchNum = ptb.touchNum or 3
    local anchorPoint = ptb.anchorPoint or ccp(0, 0)
    
    local function callBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return getLenFun and getLenFun() or len
        elseif fn=="tableCellSizeForIndex" then
            if getCellHFun then
                cellH=getCellHFun(idx)
            end
            return  CCSizeMake(G_VisibleSizeWidth,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if getCellHFun then
                cellH=getCellHFun(idx)
            end
            callFun(cell, idx, cellH)

            return cell
        elseif fn=="ccTouchBegan" then
            moveFun(false)
            return true
        elseif fn=="ccTouchMoved" then
            moveFun(true)
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd = LuaEventHandler:createHandler(callBack)
    tv = LuaCCTableView:createWithEventHandler(hd, sizeMake, nil)
    tv:setAnchorPoint(anchorPoint)
    tv:setPosition(posTb)
    parent:addChild(tv,childNum)

    if layerNum then
        local priority = ptb.priority or (-(layerNum - 1) * 20 - touchNum)
        tv:setMaxDisToBottomOrTop(120)
        tv:setTableViewTouchPriority(priority)
    end

    return tv
end

-- 添加按钮
function G_addBtn(parent, layerNum, posTb, btnStr, btnImg1, btnImg2, callFun, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0.5) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local touchNum=ptb.touchNum or 3 -- 响应事件层级
    local scale=ptb.scale or 1
    local tag=ptb.tag or nil
    local fsize=ptb.fsize or G_getLS(22,16)
    local enabled=ptb.enabled
    local lbTag=ptb.lbTag or ptb.ftag or nil
    local noGrayItem=ptb.noGrayItem
    local textWidth=ptb.textWidth or 100
    local textPosType=ptb.textPosType or nil
    local btnImg3=ptb.nPic or btnImg1


    local btnItem,titleLb
    if ptb.useBtn6 == true then
        btnItem,titleLb = GetButtonItem6(btnImg1,callFun,btnStr,fsize,lbTag,textWidth,textPosType,noGrayItem)
        if tag then
            btnItem:setTag(tag)
        end
    else
        btnItem,titleLb = GetButtonItem(btnImg1, btnImg2, btnImg3, callFun, tag, btnStr, fsize, lbTag,nil,nil,nil,noGrayItem)
    end
    
    btnItem:setAnchorPoint(anchorCcp)
    btnItem:setScale(scale)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(posTb)
    btnMenu:setTouchPriority(-(layerNum - 1) * 20 - touchNum);
    parent:addChild(btnMenu,childNum)

    if enabled~=nil then
        btnItem:setEnabled(enabled)
    end

    if ptb.fColor then
        titleLb:setColor(ptb.fColor)
    end

    return btnItem,btnMenu,titleLb
end

-- 添加没有打成plist的图片 jpg
function G_addSp_noPlist(parent, picPath, posTb, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0,0) -- 锚点
    local childNum=ptb.childNum -- 加载层级
    local layerNum=ptb.layerNum or nil -- 
    local callFun=ptb.callFun or function()end
    local touchNum=ptb.touchNum or 2 -- 响应事件层级
    local tag=ptb.tag or nil
    local scale=ptb.scale or 1
    local noTouch = ptb.noTouch or nil

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local upBg = nil
    if noTouch == true then
        upBg = CCSprite:create(picPath)
    else
        upBg = LuaCCSprite:createWithFileName(picPath,callFun)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    upBg:setAnchorPoint(anchorCcp)
    upBg:setPosition(posTb)
    upBg:setScale(scale)
    if childNum then
        parent:addChild(upBg,childNum)
    else
        parent:addChild(upBg)
    end

    if layerNum then
        upBg:setTouchPriority(-(layerNum - 1) * 20 - touchNum)
    end
    if tag then
        upBg:setTag(tag)
    end
    return upBg
end

-- 添加进度条
function G_addPro(parent, posTb, picPro, picBkg, curNum, maxNum, ptb)
    ptb = ptb or {}
    local anchorX=ptb.anchorX or 0 -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local opacity=ptb.opacity or 255
    local scale=ptb.scale or 1
    local isShowLb=ptb.isShowLb
    local proStr=ptb.proStr or nil
    local proStrSize=ptb.proStrSize or 22
    local scaleX=ptb.scaleX or nil

    ptb.anchorCcp=ccp(anchorX, 0.5)
    local bkgSp=G_addSp(parent, posTb, picBkg, ptb)
    local bkgW=bkgSp:getContentSize().width
    local bkgH=bkgSp:getContentSize().height

    local proScaleX = curNum/maxNum
    if proScaleX > 1 then
        proScaleX = 1
    end
    local proSp=G_addSp(bkgSp, ccp(2,bkgH*0.5), picPro, {anchorCcp=ccp(0, 0.5), scaleX=proScaleX})

    local proLb=nil
    if isShowLb or proStr then
        proLb=G_addLb(bkgSp, ccp(bkgW*0.5,bkgH*0.5), proStr or (curNum.."/"..maxNum), proStrSize, {anchorCcp=ccp(0.5,0.5)})
    end


    return bkgSp,proSp,proLb
end

-----------------------------------以下是结构/界面组合-------------------------------

-- 添加活动常用头部组合，活动时间，说明按钮，说明文字
-- G_addGroup_acTop(self.bgLayer, "xrqd_tab1", layerNum, 3)
function G_addGroup_acTop(parent, infoKey, layerNum, infoNum, st, et, type, ptb)
    ptb = ptb or {}
    local sy=ptb.sy or G_VisibleSizeHeight-160

    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local keyIdx = string.find(infoKey,"_")
    local key = keyIdx and string.sub(infoKey,1,keyIdx-1) or infoKey
    local vo = activityVoApi:getActivityVo(key)
    local backSprie = G_addScale9Sp(parent, ccp(20, sy), "ac_common_infoBkg2.png", CCRect(50,40,1,1), CCSizeMake(titleW, titleH), {anchorCcp=ccp(0,1)} )
    
    G_addAcTime(backSprie, st, et, nil, {type=type})

    local xx,lbv=G_addLabelView(backSprie, layerNum, ccp(10, 5), CCSizeMake(titleW-20,80), getlocal("ac_"..infoKey.."_desc"))
    lbv:setColor(ccc3(101,227,254))
    G_addInfoBtn(backSprie, layerNum, ccp(titleW-50, titleH-35), infoNum, "ac_"..infoKey.."_info")

    return backSprie
end

--添加奖励展示按钮
function G_addGroup_showRewardBtn(parent, posTb, titleTb, rdTb, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0.5,0) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local layerNum=ptb.layerNum or nil -- 
    local touchNum=ptb.touchNum or 2 -- 响应事件层级
    local scale=ptb.scale or 0.8
    local btnPic=ptb.btnPic or "ac_common_reward.png"
    local btnLb=ptb.btnLb or getlocal("activity_bzdh_award")
    local type=ptb.type or 1 --1 文字在按钮下面 2 文字在按钮里
    local size=ptb.size or CCSizeMake(600, 650)

    local function clickBoxHandler()
        G_showReward_new(layerNum+1, size, nil, nil, titleTb, rdTb)
    end

    local callFun=ptb.callFun or clickBoxHandler

    local giftSp = G_addSp(parent, posTb, btnPic, {anchorCcp=anchorCcp, layerNum=layerNum, callFun=callFun, childNum=childNum, scale=scale})
    local giftLb
    if type==1 then
        giftLb = G_addWrapLb(giftSp, ccp(giftSp:getContentSize().width*0.5,0), btnLb, 25, 100, {anchorCcp=ccp(0.5, 1), lbType="center"})
    else
        giftLb = G_addWrapLb(giftSp, ccp(giftSp:getContentSize().width*0.5,giftSp:getContentSize().height*0.5), btnLb, G_getLS(22,16), giftSp:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    end

    return giftSp,giftLb
end

-- 批量分解 选择颜色通用面板
function G_decomposeSelectColorSD(layerNum, parent, okCallBack, maxColor, colorNameKey, fontColorTb)
    require "luascript/script/game/scene/gamedialog/armyUniform/decomposeSelectColorSD"
    local td = decomposeSelectColorSD:new()
    td:init(layerNum, parent, okCallBack, maxColor, colorNameKey, fontColorTb)
end

--添加弹框，内容自定义
function G_showNewDialog(layerNum,dialogSize)
    
    require "luascript/script/game/scene/gamedialog/activityAndNote/showAnyDialog"
    local sd=showAnyDialog:new()
    local td=sd:init(layerNum,dialogSize)
    return sd,td,dialogSize.width, dialogSize.height-60
end

-- 横向显示奖励道具的tableview
function G_addRewardListTableView(parent,tvSize,tvPos,layerNum,rewardTb,params)
    local cellWidth,cellHeight= 125,tvSize.height
    local cellNum = SizeOfTable(rewardTb)
    local itemSpace = 25
    local isShowNum = true
    local isShowFDJ
    local showBox = true
    if params then
        isShowNum = params.isShowNum==nil and isShowNum or params.isShowNum
        cellWidth = params.cellWidth or cellWidth
        itemSpace = params.itemSpace or itemSpace
        isShowFDJ = params.isShowFDJ or false
    end
    local listTv
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(rewardTb[idx+1],cellWidth-itemSpace,true,layerNum+1,checkTvScroll,nil,nil,nil,nil,isShowNum,cellWidth-itemSpace,20,true,true)
            iconSp:setPosition(cellWidth/2,cellHeight/2)
            iconSp:setTouchPriority(-(layerNum-1)*20-3)
            cell:addChild(iconSp)
            if isShowFDJ == true and rewardTb[idx+1].type ~= "smda" then
                G_showPropDetail2(rewardTb[idx+1].key,iconSp,nil,checkTvScroll,layerNum,nil,0,rewardTb[idx+1].type,-(layerNum-1)*20-4)
            end
            if rewardTb[idx+1].showSMark1 then
                local sBg = G_addSp(iconSp, ccp(0, iconSp:getContentSize().height), "itemSmark_1.png", {anchorCcp=ccp(0,1)})
                local percentLb= G_addWrapLb(sBg, ccp(17, 32), rewardTb[idx+1].showSMark1, G_getLS(18, 14), 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                percentLb:setRotation(-45)
            end

            if params and params.isTradeWar == true then
                if rewardTb[idx+1].robFlag == true then
                    G_addSp(iconSp, ccp(G_getW(iconSp)/2, G_getH(iconSp)/2), "tradeWar_robFlag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
                end
                if rewardTb[idx+1].tradeWarDoubleFlag == true then
                    G_addSp(iconSp, ccp(G_getW(iconSp), G_getH(iconSp)-3), "tradeWar_doubleFlag.png", {noTouch=true, anchorCcp=ccp(1, 0.5), childNum=10})
                end
                if rewardTb[idx+1].tradeWarNewRwdFlag == true then
                    G_addSp(iconSp, ccp(0, G_getH(iconSp)), "newUI_icon_new.png", {noTouch=true, anchorCcp=ccp(0.25, 0.75), childNum=10, scale=0.8})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(tvSize.width,tvSize.height),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    if isShowFDJ == true then
        listTv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    end
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(tvPos)
    listTv:setMaxDisToBottomOrTop(50)
    parent:addChild(listTv)
end

-- 图标添加冷区效果 黑色遮罩从上到下减少
function G_addIconCdAction(parent,leftTime,totalTime)

    local blackHeight = leftTime / totalTime * parent:getContentSize().height

    local blackSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
    blackSp:setAnchorPoint(ccp(0.5,0))
    blackSp:setContentSize(CCSizeMake(parent:getContentSize().width,blackHeight))
    blackSp:setPosition(getCenterPoint(parent))
    blackSp:setOpacity(200)
    blackSp:setPosition(parent:getContentSize().width/2,0)
    parent:addChild(blackSp,10)

    local scaleTo = CCScaleTo:create(leftTime,1,0)
    blackSp:runAction(scaleTo)
end

function G_createComboBoxBtn(lbStr,data,callFun,layerNum,defaultIdx,idTb,bkgW,doNotFlag,selectShowDirect,tvPosType,params)
    require "luascript/script/game/scene/gamedialog/CCListView"
    local listView = CCListView:new()
    local lvSp = listView:create(lbStr, data, callFun, layerNum, defaultIdx, idTb, bkgW, doNotFlag, selectShowDirect, tvPosType, params)
    if params.pos then
        lvSp:setPosition(params.pos[1], params.pos[2])
    end
    local showProNum = nil
    if params.showProNum then
        showProNum = params.showProNum
    end
    params.parent:addChild(lvSp, showProNum)
    return listView
end

-- 通用的本地存字符串 判断是否提示过
function G_commonStringSave(key)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local saveKey = "commonString_"..key.."@"..zoneId.."@"..uid
    CCUserDefault:sharedUserDefault():setStringForKey(saveKey,"1")
    CCUserDefault:sharedUserDefault():flush()
end
function G_commonStringSave2(key,value)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local saveKey = "commonString_"..key.."@"..zoneId.."@"..uid
    CCUserDefault:sharedUserDefault():setStringForKey(saveKey,value)
    CCUserDefault:sharedUserDefault():flush()
end

-- 通用的本地读字符串 判断是否提示过
function G_commonStringCheck(key)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local saveKey = "commonString_"..key.."@"..zoneId.."@"..uid
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(saveKey)
    if valueStr=="1" then
        return false
    else
        return true
    end
end

function G_commonStringCheck2(key)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local saveKey = "commonString_"..key.."@"..zoneId.."@"..uid
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(saveKey)
    return valueStr
end

-- 小面板 带tableview 加遮罩 并实现点击黑色区域关闭小面板
function G_addTouchForbidForSD(parent, topY, bottomY, touchLv, closeFunc)
    for k = 1, 4 do
        local forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), k > 2 and closeFunc or (function()end))
        forbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        forbidSp:setVisible(false)
        forbidSp:setTouchPriority(touchLv)
        parent:addChild(forbidSp)

        if k == 1 then
            forbidSp:setAnchorPoint(ccp(0.5, 0))
            forbidSp:setPosition(parent:getContentSize().width / 2, topY)
        elseif k == 2 then
            forbidSp:setAnchorPoint(ccp(0.5, 1))
            forbidSp:setPosition(parent:getContentSize().width / 2, bottomY)
        elseif k == 3 then
            forbidSp:setAnchorPoint(ccp(0.5, 0))
            forbidSp:setPosition(parent:getContentSize().width / 2, parent:getContentSize().height)
            forbidSp:setTouchPriority(touchLv - 1)
        elseif k == 4 then
            forbidSp:setAnchorPoint(ccp(0.5, 1))
            forbidSp:setPosition(parent:getContentSize().width / 2, 0)
            forbidSp:setTouchPriority(touchLv - 1)
        end
    end
end

function G_getPanelBgPicName(bgSrc,params)
    if base.closeNewPanelSwitch ~= 1 and (params == nil or params.bgUseParam ~= true) then
        return "panelBg_2020.png"
    else
        return bgSrc
    end
end

function G_getPanelBgRect(inRect,params)
    if base.closeNewPanelSwitch ~= 1 and (params == nil or params.bgUseParam ~= true) then
        return CCRect(172, 100, 2, 2)
    else
        return inRect
    end
end

function G_getCloseBtnPicName(btnStr1,btnStr2)
    if base.closeNewPanelSwitch ~= 1 then
        return "closeBtn_2020.png","closeBtn_Down_2020.png"
    else
        return btnStr1,btnStr2
    end
end

-- 根据开关获取按钮图片 pic1为正常 pic2为按下状态 tag为按钮图片id
function G_getButtonPicName(tag, pic1, pic2)
    if base.closeNewPanelSwitch ~= 1 then
        return "newCommonBtn_"..tag.."_1.png","newCommonBtn_"..tag.."_2.png"
    else
        return pic1, pic2
    end
end

function G_addIconRedTipSp(parent,noAction,pos)
    local redTipSp=CCSprite:createWithSpriteFrameName("IconTip.png")
    local posTmp = pos or ccp(parent:getContentSize().width-redTipSp:getContentSize().width/2-5,parent:getContentSize().height-redTipSp:getContentSize().height/2-2)
    redTipSp:setPosition(posTmp)
    redTipSp:setTag(757)
    parent:addChild(redTipSp)
    if noAction~=true then
        G_addShake(redTipSp) --tip晃动
    end
end

-- 添加红点
function G_addRedPointSp(parent,pos,scale)
    if parent then

        if parent:getChildByTag(30303) ~= nil then
            do return end
        end

        local redPointSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        redPointSp:setAnchorPoint(ccp(0.5, 0.5))
        if pos then
            redPointSp:setPosition(pos)
        else
            redPointSp:setPosition(parent:getContentSize().width, parent:getContentSize().height)
        end
        redPointSp:setTag(30303)
        if scale then
            redPointSp:setScale(scale)
        end
        parent:addChild(redPointSp, 10)
        return redPointSp
    end
end

-- 移除红点
function G_removeRedPointSp(parent)
    if parent then
        if parent:getChildByTag(30303) == nil then
            do return end
        end
        local sp = tolua.cast(parent:getChildByTag(30303),"CCSprite")
        if sp then
            sp:removeFromParentAndCleanup(true)
            sp = nil
        end
    end
end

-- 弹框提示文字 layerNum为空则默认99
function G_showSureSD(tipsString, layerNum, callBack)
    smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), tipsString, nil, layerNum or 99, nil, callBack)
end

function G_showTipsDialog(tipsString, tipsFontSize, newLayerNum)
    tipsFontSize = tipsFontSize or 28
    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipsString, tipsFontSize, nil, nil, nil, nil, nil, newLayerNum)
end

--简易 数字文本输入框 -- useInVeri: 用于验证码使用
function G_editBoxWithNumberShow(parent, zorder, pos, boxSp, bosSize, min, max, newNum, numLb, inputCallBack, useInVeri)
    local function editHandle(fn, eB, str, type)
        if not tonumber(str) then
            numLb:setVisible(false)
            eB:setText("")
        end
        if type == 1 then--检测文本内容变化
            numLb:setVisible(false)
            if str == nil then
                eB:setText(tostring(min))
            else
                local num = tonumber(str)
                if num then
                    if num > max then
                        num = max
                        eB:setText(tostring(num))
                    elseif num < min then
                        num = min
                        eB:setText(tostring(num))
                    else
                        eB:setText(str)
                    end
                    if useInVeri then
                        if tonumber(str) > max or tonumber(str) < min then
                            newNum = num
                        else
                            newNum = str
                        end
                    else
                        newNum = num
                    end
                    numLb:setString(tostring(newNum))
                    if inputCallBack then
                        inputCallBack(newNum)
                    end
                end
            end
        elseif type == 2 then
            eB:setVisible(false)
            numLb:setVisible(true)
        end
    end
    local editXBox = CCEditBox:createForLua(bosSize, boxSp, nil, nil, editHandle)
    editXBox:setPosition(pos)
    if G_isIOS() == true then
        editXBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editXBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    editXBox:setVisible(false)
    parent:addChild(editXBox, zorder or 5)
    
    return editXBox, newNum
end

-- 显示购买资源的面板 resType 1铁 2铝 3钛 4石油 5稀土
function G_showBuyResDialog(layerNum, resType, needResNum, callFun)
    require "luascript/script/componet/buyResSmallDialog"
    local td=buyResSmallDialog:new()
    td:init(layerNum+1, resType, needResNum, callFun)
end

-- 消耗某种物品兑换另一种物品的弹板
function G_showPropExchangeSD(layerNum,buyItem,costItemTb,costItemNumTb,ptb)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3ExchangeSDNew"
	local td = acRcxl3ExchangeSDNew:new(buyItem,costItemTb,costItemNumTb,ptb)
	local titleStr = getlocal("ac_rcxl3_dhTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 550, noTouch=true}
    params.buyItem = buyItem
    params.costItemTb = costItemTb
    params.costItemNumTb = costItemNumTb
    params.ptb = ptb

	if ptb and ptb.isChristmas == true then
		params.bkg="panelBgSD_Christmas.png"
		params.bottomDeco="Christmas2023"
		params.closeBtnPic = "btnClose_SD.png"
	end
	td:init(params)
end

--调试用添加断点位置显示调用堆栈 [2021/06/09 by wangdongqi]
function G_callShowAndPause()
    print(debug.traceback("-----begin------"))
    os.exit()
end

-- 文本字号缩小加换行处理 （字号差距过大时可能处理较慢） [add by wangdongqi]
-- @param lb 需要处理的文本
-- @param bigWidth 文本最大宽度
-- @param bigsize 最大字号
-- @param smallsize 最小字号
function G_getLbFrontSize(lb,bigWidth, bigsize,smallSize)
    for i = bigsize, smallSize, -1 do
        lb:setFontSize(i)
        local width = lb:getContentSize().width
        if width <= bigWidth then
            break
        end
        if i == smallSize and width > bigWidth then
            lb:setFontSize(i)
            lb:setDimensions(CCSizeMake(bigWidth, 0))
        end
    end
end

function G_ptb(tb)
    print("ptb......1" )
    for k,v in pairs(tb) do
        if v then
            for m,n in pairs(v) do
                print(k, v, m, n)
            end
        else
            print(k, v)
        end
    end
    print("ptb......2")
end

G_buffInfoLayer = nil
-- 战斗界面 显示buff图标的信息小面板
function G_showBattleBuffInfo(params)

    local parent = params.parent
    local layerNum = params.layerNum
    local nameStr = params.nameStr
    local descStr = params.descStr
    local iconX, iconY = params.x, params.y

    local function clickHandler( ... )
        if G_buffInfoLayer and tolua.cast(G_buffInfoLayer, "LuaCCScale9Sprite") then
            G_buffInfoLayer:removeFromParentAndCleanup(true)
            G_buffInfoLayer = nil
        end
    end

    local pos = CCDirector:sharedDirector():convertToGL(ccp(iconX,iconY))
    G_buffInfoLayer = LuaCCScale9Sprite:createWithSpriteFrameName("battle_fleetBuff_bg.png",CCRect(18,50,2,2),clickHandler)
    G_buffInfoLayer:setContentSize(CCSizeMake(300,300))
    if pos.x <= parent:getContentSize().width/2 then
        G_buffInfoLayer:setAnchorPoint(ccp(0,1))
    else
        G_buffInfoLayer:setAnchorPoint(ccp(1,1))
    end
    G_buffInfoLayer:setPosition(iconX, iconY)
    G_buffInfoLayer:setTouchPriority(-(layerNum-1)*20-9)
    parent:addChild(G_buffInfoLayer,4)

    local touchLayerSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),clickHandler)
    touchLayerSp:setContentSize(CCSizeMake(G_VisibleSizeWidth*2,G_VisibleSizeHeight*2))
    touchLayerSp:setAnchorPoint(ccp(0.5,0.5))
    touchLayerSp:setPosition(G_buffInfoLayer:getPosition())
    touchLayerSp:setTouchPriority(-(layerNum-1)*20-5)
    touchLayerSp:setOpacity(0)
    G_buffInfoLayer:addChild(touchLayerSp,3)

    local nameStrLb = GetTTFLabelWrap(getlocal(nameStr),G_t4,CCSizeMake(G_buffInfoLayer:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameStrLb:setAnchorPoint(ccp(0,0.5))
    G_buffInfoLayer:addChild(nameStrLb)

    local descStrLb = GetTTFLabelWrap(getlocal(descStr),G_getLS(22,18),CCSizeMake(nameStrLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descStrLb:setAnchorPoint(ccp(0,1))
    G_buffInfoLayer:addChild(descStrLb)

    G_buffInfoLayer:setContentSize(CCSizeMake(G_buffInfoLayer:getContentSize().width,47 + 10 + descStrLb:getContentSize().height + 20))

    nameStrLb:setPosition(15, G_buffInfoLayer:getContentSize().height - 23)

    descStrLb:setPosition(nameStrLb:getPositionX(), G_buffInfoLayer:getContentSize().height - 57)
end

-- 选择数量小面板(通用)
-- 上部分会显示道具的图标,点击图标可显示详情,下方可显示预计获得,底下可显示操作按钮,按钮上方可显示图标和数量
function G_showSelectNumNewSD(params)
    require "luascript/script/componet/newSmallCommon/newSelectNumCommonSD"
    local td = newSelectNumCommonSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
    td:init(initData)
end

-- 上面方法的一个使用案例
function G_showSelectNumNewSDQuick(layerNum,callback,buyItem,maxBuyNum,costItem,costSpScale,costItem2,costSpScale2,paramTb)
    local params = {} -- newSmall的基础参数
    params.layerNum = layerNum
    params.titleStr = getlocal("tender_select_num_title")
    if paramTb and paramTb.titleStr then
        params.titleStr = paramTb.titleStr
    end
    params.width = 540
    params.height = 500
    if paramTb and paramTb.height then
        params.height = paramTb.height
    end
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    if paramTb and paramTb.dataTb then
        params.dataTb = paramTb.dataTb
    end
    params.dataTb.selectCallBack = callback
    params.dataTb.item = buyItem
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("code_gift")}
    if paramTb and paramTb.btnStr then
        params.dataTb.btn.str = paramTb.btnStr
    end
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { name=costItem.name, pic = costItem.pic, num = costItem.num, scale = costSpScale or 1}
    if costItem2 then
        params.dataTb.costItem2 = { pic = costItem2.pic, num = costItem2.num, scale = costSpScale2 or 1}
    end
    G_showSelectNumNewSD(params)
end

-- 购买道具小面板 中间显示道具，下方文字描述，底部是确定和取消按钮
function G_showBuyPropSD(layerNum,buyItem,costItem,confirmFunc,params)
    if params == nil then
        params = {}
    end
    require "luascript/script/componet/newSmallCommon/newBuyPropCommonSD"
    local td = newBuyPropCommonSD:new()
    local initData = {buyItem=buyItem, costItem=costItem, confirmFunc=confirmFunc, layerNum = layerNum, titleStr = params.titleStr or getlocal("buy"), width = params.width or 530, height = params.height or 400, jpgBg=true}
    td:init(initData)
end

-- 直购礼包 奖励选择通用面板 (cover: 至臻精选)
-- params里面:  
--    choiceR: 可选的奖励配置(格式化之后的getItemIcon能直接用) 
--    choiceCallBack: 选择之后回调函数会传回选择的id
--    choiceIdx: 默认选择的道具idx
function G_showBagRewardChoiceSD(params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acNzcxRewardSelectSD"
    local td = acNzcxRewardSelectSD:new()
    local initData = {choiceIdx=params.choiceIdx, choiceR=params.choiceR, choiceCallBack=params.choiceCallBack, layerNum = params.layerNum, titleStr = params.titleStr or getlocal("ac_nzcx_choiceTitle"), width = params.width or 540, height = params.height or 720, jpgBg=true}
    td:init(initData)
end

-- 给一个label添加下划线(不支持换行)
function G_labelAddUnderLine(targetLb,hAlignment,color)

    local tmpLb = GetTTFLabel(targetLb:getString(),targetLb:getFontSize())
    local len = tmpLb:getContentSize().width
    if len > targetLb:getContentSize().width then
        len = targetLb:getContentSize().width
        do return end
    end


    local underLineLb = GetTTFLabel("_",targetLb:getFontSize())
    underLineLb:setScaleX(len/underLineLb:getContentSize().width)
    targetLb:addChild(underLineLb)

    local anchorPos1 = 0
    if hAlignment == kCCTextAlignmentLeft then
        anchorPos1 = 0
    elseif hAlignment == kCCTextAlignmentCenter then
        anchorPos1 = 0.5
    elseif hAlignment == kCCTextAlignmentRight then
        anchorPos1 = 1
    end

    underLineLb:setAnchorPoint(ccp(anchorPos1, 0))
    underLineLb:setPosition(targetLb:getContentSize().width*anchorPos1+1,-5)
    if color ~= nil then
        underLineLb:setColor(color)
    end
end

function G_createTableView(tvSize, cellNum, cellSize, cellCallFunc, isHorizontal)
    local cellCount = cellNum or 0
    if type(cellNum) == "function" then
        cellCount = cellNum()
    end
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            if type(cellNum) == "function" then
                cellCount = cellNum()
            end
            return cellCount
        elseif fn == "tableCellSizeForIndex" then
            return (type(cellSize) == "function") and cellSize(idx, cellCount) or cellSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            if type(cellCallFunc) == "function" then
                local cSize = (type(cellSize) == "function") and cellSize(idx, cellCount) or cellSize
                cellCallFunc(cell, cSize, idx, cellCount)
            end
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(function(...) return tvCallBack(...) end)
    if isHorizontal == true then
        return LuaCCTableView:createHorizontalWithEventHandler(hd, tvSize, nil)
    else
        return LuaCCTableView:createWithEventHandler(hd, tvSize, nil)
    end
end

function G_showInfoTips(layerNum, maxNum, strKey, valueTb)
    local tabStr={}
    table.insert(tabStr, "\n")
    for i=maxNum, 1, -1 do
        table.insert(tabStr, getlocal(strKey..i, valueTb and valueTb[i] or {}))
        table.insert(tabStr, "\n")
    end
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,G_getLS(22,18),nil)
    sceneGame:addChild(dialog,layerNum+1)
end
-- 获取道具的特效颜色 绿蓝紫等
function G_getPropEffectColorId(item)
    local color = 1
    if item and type(item) == "table" then
        if item.type == "p" then
            local cfg = propCfg[item.key]
            color = cfg.effectColor
        elseif item.type == "h" then
            color = item.num
        end
    end
    return color
end

local ldEffectLayer,ldRewardLayer,ldShowEndFlag = nil,nil,false

-- 确定或取消小面板 分布式引导跳过使用
-- centerStr:中间显示的文字
-- callBack1:点击确定按钮回调
-- callBack2:点击取消按钮回调
function G_showSureAndCancle(layerNum,centerStr,callBack1,callBack2,params)
    require "luascript/script/componet/newSmallCommon/newSureAndCancleSD"
    local td = newSureAndCancleSD:new()
    local redCenterStr = params and params.redCenterStr or nil
    local initData = {layerNum = layerNum, centerStr = centerStr, redCenterStr=redCenterStr, confirmFunc = callBack1, cancleFunc = callBack2}
    td:init(initData)
end

-- 确定或取消小面板 通用的
-- centerStr:中间显示的文字
-- callBack1:点击确定按钮回调
-- callBack2:点击取消按钮回调
function G_showSureAndCancle2(layerNum,centerStr,callBack1,callBack2)
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack1,getlocal("dialog_title_prompt"),centerStr,nil,layerNum,nil,nil,callBack2)
end

function getCenterPoint(sp)
    return G_getC(sp)
end

function G_addNode(parent, posTb, ptb)
    ptb = ptb or {}
    local node = CCNode:create()
    if ptb.size then
        node:setContentSize(ptb.size)
    end
    if ptb.tag then
        node:setTag(ptb.tag)
    end
    node:setAnchorPoint(ptb.anchorCcp or ccp(0.5, 0.5))
    node:setPosition(posTb or ccp(0, 0))
    if ptb.scaleX then
        node:setScaleX(ptb.scaleX)
    end
    if ptb.scaleY then
        node:setScaleY(ptb.scaleY)
    end
    if ptb.scale then
        node:setScale(ptb.scale)
    end
    if ptb.rotate then
        node:setRotation(ptb.rotate)
    end
    local zorder = ptb.zorder or 0
    if ptb.childNum then
        zorder = ptb.childNum
    end
    parent:addChild(node, zorder)
    return node
end

-- 获取数字图片作
-- pictureName: 图片名前缀
-- pictureWidth: 图片间隔 不知道就写55
-- 如果需要加号或者百分号，需要添加plist: "public/acZshp/acZshp"
function G_getNumPictureLabel(num, pictureName, pictureWidth, havePer, haveAdd)
    local numNode = CCNode:create()
    local len = string.len(tostring(num))
    local total = tonumber(num)
    local width = 0
    if haveAdd == true then -- 加号
        local beginNum = CCSprite:createWithSpriteFrameName("ac_zshp_card_num_jia.png")
        numNode:addChild(beginNum)
        width = width + beginNum:getContentSize().width
        for i = 1,  len do
            local lastNum = math.floor(total / math.pow(10, len - i))
            total = total % math.pow(10, len - i)
            local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
            numNode:addChild(numspr)
            numspr:setPositionX(pictureWidth * i)
            width = width + numspr:getContentSize().width
        end
    else
        for i = 1, len do
            local lastNum = math.floor(total / math.pow(10, len - i))
            total = math.floor(total) % math.pow(10, len - i)
            local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
            numNode:addChild(numspr)
            numspr:setPositionX(pictureWidth * (i-1))
            width = width + numspr:getContentSize().width
        end 
    end
    if havePer == true then -- 百分号
        local endnum = CCSprite:createWithSpriteFrameName(pictureName.."bai"..".png")
        numNode:addChild(endnum)
        endnum:setPositionX(pictureWidth * (len + 1))
        width = width + endnum:getContentSize().width
    end
    return numNode,width
end

-- 将科学计数法转换成完成数字的字符串
function G_getNumberString(number)
    -- number数据长度限制
    local numberLimit = 100000000000000
    local str = ""
    if number>=numberLimit then
        local headNum = math.floor(number/(numberLimit/100))
        local backNum = number-headNum*(numberLimit/100)
        local zeroStr = "" -- 补足可能被去掉的0
        local headLen = string.len(headNum)
        local backLen = string.len(backNum)
        
        local totalLen = headLen + (string.len(numberLimit/100) - 1) -- 实际应该显示的数字的总长度
        local leftLen = totalLen - (backLen + headLen)
        if leftLen > 0 then
            for i=1, leftLen do
                zeroStr = zeroStr.."0"
            end
        end
        str = headNum..zeroStr..backNum
    else
        str = tostring(number)
    end
    return str
end
-- 获取道具的特效颜色 绿蓝紫等
function G_getPropEffectColorId(item)
    local color = 1
    if item and type(item) == "table" then
        if item.type == "p" then
            local cfg = propCfg[item.key]
            color = cfg.effectColor
        elseif item.type == "h" then
            color = item.num
        end
    end
    return color
end

local ldEffectLayer,ldRewardLayer,ldShowEndFlag = nil,nil,false

-- 通用的 抽奖展示动画 （军装抽奖的简化版）
-- 单抽和十连抽都可以
-- rewardData是FormatItem之后的格式就行
function G_lotteryDisplayRewardAction(parent,layerNum,rewardData,params)
    if ldEffectLayer then
        do return end
    end

    local reward = {}
    -- 奖励格式特殊处理
    if rewardData[1] and rewardData[1].award then
        for k,v in pairs(rewardData) do
            table.insert(reward, v.award)
        end
    else
        reward = rewardData
    end

    -- 转化的道具的信息
    local convertTb = params and params.convertTb or {}
    local convertP = params and params.convertP or nil
    local convertFormat = params and params.convertFormat or nil
    
    local lotteryNum = SizeOfTable(reward)
    
    ldEffectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    ldEffectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    ldEffectLayer:setAnchorPoint(ccp(0.5, 0))
    ldEffectLayer:setPosition(G_VisibleSizeWidth / 2, 0)
    ldEffectLayer:setOpacity(0)
    ldEffectLayer:setTouchPriority(-(layerNum - 1) * 20 - 5)
    parent:addChild(ldEffectLayer, 3)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(ldEffectLayer:getContentSize().width / 2, G_VisibleSizeHeight/2)
    ldEffectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        ldEffectLayer:removeFromParentAndCleanup(true)
        ldEffectLayer = nil
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate, effectEndFunc, fadeOut})
    effectSp:runAction(seq)
    
    local function clickRewardLayer()
        if ldShowEndFlag == true and ldRewardLayer then
            ldRewardLayer:removeFromParentAndCleanup(true)
            ldRewardLayer = nil
        end
        if params and params.endCallBack then
            params.endCallBack()
        end
    end
    ldShowEndFlag = false
    ldRewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    ldRewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    ldRewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    ldRewardLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    ldRewardLayer:setOpacity(0)
    ldRewardLayer:setTouchPriority(-(layerNum - 1) * 20 - 5)
    parent:addChild(ldRewardLayer, 21)
    
    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(9, 9, 2, 2), function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5, 0.5))
    heiseSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    heiseSp:setOpacity(0)
    ldRewardLayer:addChild(heiseSp, 1)

    local waitShowList = {}

    local rewardNameBg
    if lotteryNum==1 then
        rewardNameBg = CCSprite:createWithSpriteFrameName("ui22_headerBg.png")
        rewardNameBg:setPosition(ldRewardLayer:getContentSize().width/2,ldRewardLayer:getContentSize().height/2-135)
        ldRewardLayer:addChild(rewardNameBg,5)
        table.insert(waitShowList,rewardNameBg)
    end

    if params and params.shenHeTip then
        local shenHeLb = G_addLb(ldRewardLayer, ccp(ldRewardLayer:getContentSize().width/2, G_getH(ldRewardLayer)-100), params.shenHeTip, G_t4, {anchorCcp=ccp(0.5,0.5),childNum=5})
        table.insert(waitShowList,shenHeLb)
    end

    -- 标题底
    local topTitleBg 
    if params and params.titlePic then
        topTitleBg = G_addSp(ldRewardLayer,ccp(G_getW(ldRewardLayer)/2,G_getH(ldRewardLayer)- G_is5x(130, 50)),params.titlePic,{noTouch = true,anchorCcp=ccp(0.5,1), childNum=5})
        table.insert(waitShowList,topTitleBg)
        
        local titleLb = G_addLb(topTitleBg, ccp(G_getW(topTitleBg)/2, 40), getlocal("ac_bsky_get_title"),G_getLS(50,30),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(253, 249, 227), childNum=2})
        local titleLb1 = G_addLb(topTitleBg, ccp(G_getW(topTitleBg)/2+3, 40-3), getlocal("ac_bsky_get_title"),G_getLS(50,30),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(24, 35, 51), childNum=1})
        table.insert(waitShowList,titleLb)
        table.insert(waitShowList,titleLb1)
    else
        local titleLb = G_addLb(ldRewardLayer, ccp(ldRewardLayer:getContentSize().width/2, G_getH(ldRewardLayer)-150), getlocal("you_get_title"), G_t4, {anchorCcp=ccp(0.5,0.5),childNum=5,fColor=G_ColorWhite})
        table.insert(waitShowList,titleLb)
    end

    local oneRowNum = 3
    local cellWidth = (G_VisibleSizeWidth - 40) / oneRowNum
    local iconSpList = {}
    local lightSpList = {}
    local iconHeight = 100
    local eachLineH = 160
    if (convertTb and next(convertTb)) or convertFormat then
        eachLineH = 190
    end
    local isLhlj = false
    if params and params.isLhlj == true then
        isLhlj = true
    end

    for k, v in pairs(reward) do
        local showNum = true
        if isLhlj == true then
            showNum = false
        end
        local iconSp = G_addItem(ldRewardLayer,layerNum,ccp(9999, 0),iconHeight,v,{anchorCcp = ccp(0.5,0.5),islhlj=isLhlj, touchNum=6, isShowNum=showNum, childNum=2})
        iconSp:setScale(0)

        if v.type == "pdn" then --海神雕像抽奖特殊处理
            if (v.key == "p1" and v.num > 4) or v.key == "p2" then
                G_addRectFlicker(iconSp,1.4,1.4)
            end
        end

        local scaleV = iconHeight/iconSp:getContentSize().width

        if params and params.showHeroFlicker == true and v.type == "h" and v.eType=="h" then
            local productOrder = v.num
            local flickerPic = G_flickerTb[productOrder]
            G_addOneEff(iconSp, getCenterPoint(iconSp), 15, flickerPic, {delay = 0.1, childNum=3, scale=1.5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end

        local nameStrLb
        local converIconY
        local converSpY = 30
        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(ldRewardLayer))

            nameStrLb = GetTTFLabel(v.name,G_t4)
            nameStrLb:setColor(G_ColorWhite)
            nameStrLb:setPosition(getCenterPoint(rewardNameBg))
            rewardNameBg:addChild(nameStrLb)

            converIconY = iconSp:getPositionY()-iconHeight/2-25
        else
            converSpY = 5
            iconSp:setPosition(k == 10 and G_VisibleSizeWidth / 2 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth), G_VisibleSizeHeight / 2 + 250 - (math.floor((k - 1) / oneRowNum) * eachLineH))
        
            nameStrLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(iconHeight+20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameStrLb:setAnchorPoint(ccp(0.5,1))
            nameStrLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight/2-5)
            ldRewardLayer:addChild(nameStrLb,3)

            converIconY = iconSp:getPositionY()-iconHeight/2-70
        end
        table.insert(waitShowList,nameStrLb)

        if (convertTb[tostring(k)] and convertP) or (convertFormat and convertFormat[k] and convertFormat[k] ~= -1) then
            local cProp = convertP or convertFormat[k]
            local pNumStr = convertTb[tostring(k)] or convertFormat[k].num
            local convertArrowPic = "ac_jlxy_jt.png"
            if params and params.convertArrowPic then
                convertArrowPic = params.convertArrowPic 
            end
            local convertSp = G_addSp(iconSp,ccp(15, converSpY),convertArrowPic,{anchorCcp=ccp(1,1), scale=1/scaleV})
            -- 转化的道具以及数量
            local convertIcon = G_addItem(ldRewardLayer, layerNum, ccp(iconSp:getPositionX(), converIconY), 40, cProp, {anchorCcp=ccp(1,0.5),childNum=2,isNoBg=true, touchNum=5})

            local numLb = G_addLb(ldRewardLayer,ccp(iconSp:getPositionX()+10, converIconY),pNumStr,20,{anchorCcp=ccp(0,0.5)})

            table.insert(waitShowList,convertSp)
            table.insert(waitShowList,convertIcon)
            table.insert(waitShowList,numLb)
        end
        table.insert(iconSpList, iconSp)
        
        -- 道具品阶等级（绿蓝紫橙红等）
        local qualityLv = G_getPropEffectColorId(v)
        if qualityLv then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. (qualityLv) .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            ldRewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if qualityLv >= 5 then
                local xuanzhuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan1.png")
                xuanzhuan1Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan1Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan1Sp:setVisible(false)
                ldRewardLayer:addChild(xuanzhuan1Sp, 1)
                table.insert(iconSp.childList, xuanzhuan1Sp)
                
                local xuanzhuan1Rotate = CCRotateBy:create(1, 90)
                local xuanzhuan1Repeat = CCRepeatForever:create(xuanzhuan1Rotate)
                xuanzhuan1Sp:runAction(xuanzhuan1Repeat)
                
                local xuanzhuan2Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan2.png")
                xuanzhuan2Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan2Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan2Sp:setVisible(false)
                ldRewardLayer:addChild(xuanzhuan2Sp, 1)
                table.insert(iconSp.childList, xuanzhuan2Sp)
                
                local xuanzhuan2Rotate = CCRotateBy:create(1, -90)
                local xuanzhuan2Repeat = CCRepeatForever:create(xuanzhuan2Rotate)
                xuanzhuan2Sp:runAction(xuanzhuan2Repeat)
            end
        end
    end

    local btnMenu = CCMenu:create()
    btnMenu:setTouchPriority(-(layerNum+1)*20-6)
    btnMenu:setPosition(0,0)
    ldRewardLayer:addChild(btnMenu,5)

    local function confirmHandler()
        clickRewardLayer()
    end
    local confirmPic = "newUI_btn7.png"
    if params and params.confirmPic then
        confirmPic = params.confirmPic
    end
    local confirmItem = GetButtonItem6(confirmPic,confirmHandler,getlocal("confirm"),G_t5, 111)
    confirmItem:setPosition(G_VisibleSizeWidth/2,G_is5x(70,20))
    btnMenu:addChild(confirmItem)
    table.insert(waitShowList,confirmItem)


    local confirmLb = tolua.cast(confirmItem:getChildByTag(111), "CCLabelTTF")
    if confirmLb then
        if string.find(confirmPic, "ac_lhlj_btn_") ~= nil then
            confirmLb:setColor(ccc3(51, 51, 51))
        end 
    end

    if params and params.btnInfo then

        confirmItem:setPositionX(G_VisibleSizeWidth/4)

        local function lotteryHandler()
            clickRewardLayer()
            if params.btnInfo.func then
                params.btnInfo.func()
            end
        end

        local lotteryItem = GetButtonItem6("newUI_btn8.png",lotteryHandler,params.btnInfo.str,G_t5)
        lotteryItem:setPosition(G_VisibleSizeWidth*3/4,confirmItem:getPositionY())
        btnMenu:addChild(lotteryItem)
        table.insert(waitShowList,lotteryItem)

        local gemsSp = G_addSp(lotteryItem, ccp(lotteryItem:getContentSize().width/2, G_getH(lotteryItem)+25), "IconGold.png", {anchorCcp=ccp(1,0.5),childNum=5})
        local gemsLb = G_addLb(lotteryItem, ccp(lotteryItem:getContentSize().width/2, G_getH(lotteryItem)+25), params.btnInfo.costNum, 22, {anchorCcp=ccp(0,0.5),childNum=5})
        table.insert(waitShowList,gemsSp)
        table.insert(waitShowList,gemsLb)
    end
    
    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime, heiFadeIn})
    heiseSp:runAction(heiSeq)

    for k,v in pairs(waitShowList) do
        v:setVisible(false)
        if v.setEnabled then
            v:setEnabled(false)
        end
    end
    
    local function rwdHandler3()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local iconHeiBig = iconHeight+20
        for k, v in pairs(iconSpList) do
            local scale1,scale2,scale3,scale4 = iconHeiBig/v:getContentSize().width,iconHeight/v:getContentSize().width,1.3,1
            -- if lotteryNum==1 then
            --     scale1,scale2,scale3,scale4 = (iconHeiBig*2)/v:getContentSize().width,(iconHeight*2)/v:getContentSize().width,2.6,2
            -- end
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1, scale1, scale1)
            local iconScale2 = CCScaleTo:create(time2, scale2, scale2)
            local acList = {iconDelayTime, iconScale1, iconScale2}
            if k == lotteryNum then
                local function iconShowHandler()
                    ldShowEndFlag = true

                    for k,v in pairs(waitShowList) do
                        v:setVisible(true)
                        if v.setEnabled then
                            v:setEnabled(true)
                        end
                    end
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList)
            v:runAction(iconSeq)
            delayTmp = delayTmp + 0.13
            
            if lightSpList and lightSpList[k] then
                local lightDelayTime = CCDelayTime:create(delayTmp)
                local function lightShowHandler()
                    if lightSpList and lightSpList[k] then
                        lightSpList[k]:setScale(scale3)
                        lightSpList[k]:setVisible(true)
                    end
                    if v.childList then
                        for kk, vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2, scale4, scale4)
                local lightFade2 = CCFadeTo:create(time2, 0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime, lightShowFunc, lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)
    local rwdSeq = G_getActionSequence({CCDelayTime:create(1), rwdFunc3})
    ldRewardLayer:runAction(rwdSeq)
end

-- 添加一个带触摸事件的精灵，返回的节点为CCSprite，触摸事件是其子节点LuaCCSprite提供
-- LuaCCSprite不参与任何逻辑，只是为了实现触摸方法
-- 一切逻辑使用CCSprite，所以刷新精灵之前，对其使用G_isNull()判断是否为野指针
-- 注意！！此方法会增加两个渲染，如果当前界面渲染数量多，又要生成很多触摸精灵，此方法慎用，如果刷新逻辑多，需要思考其他的判断方法来避开野指针问题
function G_addTouchSprite(parent, posTb, pic, ptb)
    if ptb == nil then
        ptb = {}
    end
    ptb.noTouch = true -- 强制写死，防止sp初始化成LuaCCSprite
    local sp = G_addSp(parent, posTb, pic, ptb)
    if ptb.layerNum then -- 参数必须有layerNum
        local touchSp = LuaCCSprite:createWithSpriteFrameName(pic, ptb.callFun or function()end)
        touchSp:setAnchorPoint(ccp(0.5, 0.5))
        touchSp:setPosition(getCenterPoint(sp))
        touchSp:setOpacity(0)
        touchSp:setVisible(false)
        if ptb.tag then
            touchSp:setTag(ptb.tag)
        end
        touchSp:setTouchPriority(-(ptb.layerNum - 1) * 20 - (ptb.touchNum or 3))
        sp:addChild(touchSp, -1)
    end
    return sp
end


function G_showPlayerPhotoDialog(layerNum, closeCallFunc)

    local function showDialog()
        require "luascript/script/game/scene/gamedialog/playerDialog/playerPhotoDialogNew"
        local dialog=playerPhotoDialogNew:new(closeCallFunc)
        local btnTb = {getlocal("playerPhoto_p"),getlocal("playerPhoto_b"),getlocal("playerPhoto_a"),getlocal("playerPhoto_e"),getlocal("player_army_tabLb")}
        if roleTitleVoApi:checkOpen() == true then
            table.insert(btnTb, getlocal("player_roleTitle"))
        end
        if playerVoApi:checkCardOpen() then -- 名片
            table.insert(btnTb, getlocal("player_card"))
        end
        local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),btnTb,nil,nil,getlocal("player_photo_title"),true,layerNum+1)
        sceneGame:addChild(layer,layerNum+1)
    end

    local function callFun()
        if roleTitleVoApi:checkOpen() == true then
            roleTitleVoApi:requestInitData(showDialog)
        else
            showDialog()
        end
    end
    
    if base.armyUniformSwitch==1 then
        armyUniformVoApi:requestInit(callFun)
    else
        -- 刷新军装数据
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                callFun()
            end
        end
        socketHelper:aum_getimg(requestCallBack)
    end
end

function G_createCheckBox(defaultPic, selectedPic, callback)
    local switchSp1 = CCSprite:createWithSpriteFrameName(defaultPic)
    local switchSp2 = CCSprite:createWithSpriteFrameName(defaultPic)
    local menuItemSp1 = CCMenuItemSprite:create(switchSp1, switchSp2)
    local switchSp3 = CCSprite:createWithSpriteFrameName(selectedPic)
    local switchSp4 = CCSprite:createWithSpriteFrameName(selectedPic)
    local menuItemSp2 = CCMenuItemSprite:create(switchSp3, switchSp4)
    local checkBoxItem = CCMenuItemToggle:create(menuItemSp1)
    checkBoxItem:addSubItem(menuItemSp2)
    checkBoxItem:setAnchorPoint(ccp(0.5, 0.5))
    checkBoxItem:registerScriptTapHandler(function(...)
        if type(callback) == "function" then
            callback(...)
        end
    end)
    local checkBox = CCMenu:create()
    checkBox:addChild(checkBoxItem)
    return checkBox, checkBoxItem
end

-- 改变精灵的图片
function G_changeSprite(sp, pic)
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
    if frame then
        sp:setDisplayFrame(frame)
    end
end

function G_showItemGetWaySD(params)
    require "luascript/script/game/scene/gamedialog/playerDialog/playerPhotoGetSD"
    require "luascript/script/config/gameconfig/getWayCfg"
    smallDialog:showPlayerPhotoGetSD(params)
end

-- 活动道具获取途径的弹板
function G_acPropGetWaySD(params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
    local td = acFhjtbGetDiceSD:new()
    td:init(params)
end

function G_getPosByParentCenter(parent,point)
    local size = parent:getContentSize()
    return ccp(point.x + size.width/2, point.y + size.height/2)
end

-- 改变按钮的图片
function G_changeBtnNormalImage(btn, pic)
    local spNormal = CCSprite:createWithSpriteFrameName(pic)
    btn:setNormalImage(spNormal)
end

---------------------------------------------------------开箱子---------------------------------------------------------
function G_addBMLb(parent, posTb, str, src, fsize, ptb)
    ptb = ptb or {}
    local fColor = ptb.fColor or nil
    local tag = ptb.tag or nil
    local scale = ptb.scale or 1
    local scaleX = ptb.scaleX
    local scaleY = ptb.scaleY
    local zorder = ptb.zorder or 0

    local lb = GetBMLabel(str, src, fsize)
    lb:setAnchorPoint(ptb.anchorCcp or ccp(0, 0.5))
    lb:setPosition(posTb)
    lb:setScale(scale)
    parent:addChild(lb, zorder)
    
    if scaleX then
        lb:setScaleX(scaleX)
    end
    if scaleY then
        lb:setScaleY(scaleY)
    end
    if fColor then
        lb:setColor(fColor)
    end
    
    if tag then
        lb:setTag(tag)
    end
    
    return lb
end

function G_checkItemIsShowFdj(item)
    local showFangDaJing, touchPriority = false, 3
    if item.type=="p" and item.key then
        local cfg=propCfg[item.key]
        if cfg and cfg.isShow==1 then
            touchPriority = 2
            showFangDaJing = true
        end
    end
    return showFangDaJing, touchPriority
end

-- 通用的 获取途径小界面
-- propItem：道具item（FormatItem之后的，能被G_getItemIcon直接使用的）
-- wayList：获取途径key列表（key的配置在commonPropGetWaySD内部）
function G_showPropGetWaySD(layerNum, parent, propItem, wayList)
    require "luascript/script/componet/commonPropGetWaySD"
    local td = commonPropGetWaySD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("ac_ftlb_task"), width = 530, height = 550, propItem = propItem, wayList = wayList, jpgBg = true}
    td:init(initData)
end

-- 添加 说明i按钮
-- G_addInfoBtn(bkg, layerNum, ccp(1,1), 3, "ac_info")
function G_addInfoBtn_lhlj(parent, layerNum, posTb, lbNum, lbStr, ptb)
    ptb = ptb or {}
    local touchNum = ptb.touchNum or 5 -- 响应事件层级
    local anchorCcp = ptb.anchorCcp or ccp(0.5, 0.5) -- 锚点
    local childNum = ptb.childNum or 1-- 加载层级
    local paramTb = ptb.paramTb
    local vStr = ptb.vStr or ""
    local scale = ptb.scale or 1
    local fsize = ptb.fsize or G_getLS(22, 20)
    local isRich = ptb.isRich or nil
    local btnPic = ptb.btnPic or "ac_lhlj_btn_tips.png"
    local btnPicDown = ptb.btnPicDown or "ac_lhlj_btn_tips.png"
    local strKeyTb = ptb.strKeyTb or nil -- 用于处理旧的那些可以复用的文字
    local isZjdmx = ptb.isZjdmx
    
    if lbNum == nil or lbNum == 0 then
        return
    end
    local function touch(tag, object)
        if ptb.callFun then
            ptb.callFun()
            do return end
        end
        local sd = smallDialog:new()
        local tabStr = {}
        if lbNum == "" then
            table.insert(tabStr, "\n")
            table.insert(tabStr, getlocal(lbStr, paramTb or {}))
        else
            for i = lbNum, 1, -1 do
                table.insert(tabStr, "\n")
                if strKeyTb and strKeyTb[i] then
                    table.insert(tabStr, getlocal(strKeyTb[i], paramTb and paramTb[i] or {}))
                else
                    table.insert(tabStr, getlocal(lbStr..i..vStr, paramTb and paramTb[i] or {}))
                end
            end
        end
        table.insert(tabStr, "\n")
        local dialogLayer = nil
        if isZjdmx then
            dialogLayer = sd:init_zjdmx("zjdmx_panel_bkg2.png", CCSizeMake(580, 334), true, true, layerNum + 1, tabStr, fsize, nil, nil, nil, isRich)
        else
            dialogLayer = sd:init_lhlj("ac_lhlj_info_bkg.png", CCSizeMake(482, 334), true, true, layerNum + 1, tabStr, fsize, nil, nil, nil, isRich)
        end
        sceneGame:addChild(dialogLayer, layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local btnItem = GetButtonItem(btnPic, btnPicDown, btnPicDown, touch, nil, nil, 0)
    btnItem:setAnchorPoint(anchorCcp)
    btnItem:setScale(scale)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(layerNum - 1) * 20 - touchNum)
    btnMenu:setPosition(posTb)
    parent:addChild(btnMenu, childNum)
    
    return btnItem, btnMenu
end

function G_addInfoBtn_zjdmx(parent, layerNum, posTb, lbNum, lbStr, ptb)
    ptb.isZjdmx = true
    G_addInfoBtn_lhlj(parent, layerNum, posTb, lbNum, lbStr, ptb)
end

--添加带颜色的层
function G_addLayerColor(parent,pos,ptb)
    local color = ptb.color or ccc3(0,0,0)
    local r,g,b=color.r ,color.g ,color.b 
    local colorLayer = CCLayerColor:create(ccc4(r,g,b,ptb.opacity or 255))
    colorLayer:setContentSize(ptb.size or CCSizeMake(G_SW,G_SH))
    colorLayer:setPosition(pos)
    parent:addChild(colorLayer)
    return colorLayer
end

-- 格式化属性信息
function G_formatOneAtt(attType, attValue, noSymbol)
    local attNameStr = getlocal("property_"..attType)
    local attValueStr 
    if attType == "arp" or attType == "armor" or attType == "first" or attType == "anitfirst" then
        if noSymbol == true or attValue < 0 then
            attValueStr = attValue
        else
            attValueStr = getlocal("sample_build_des_07_d98", {attValue})
        end
    else
        if noSymbol == true or attValue < 0 then
            attValueStr = (attValue*100) .. "%"
        else
            attValueStr = getlocal("armorMatrix_suit_add_attr", {attValue*100})
        end
    end
    return attNameStr, attValueStr
end

-- noSymbol 不要+号
function G_formatAttInfo(attData, needSort, noSymbol)
    local formatInfo = {}
    local attrIndex={dmg=1,maxhp=2,accuracy=3,evade=4,crit=5,anticrit=6,arp=7,armor=8,critDmg=9,decritDmg=10}
	if attData then
		for k, v in pairs(attData) do
			local attNameStr, attValueStr = G_formatOneAtt(k, v, noSymbol)
			table.insert(formatInfo, {nStr=attNameStr, vStr=attValueStr, index=attrIndex[k] or 100, key=k, value=v})
		end
        if needSort == nil or needSort == true then
            local function sortFunc(a,b)
                if a and b and a.index and b.index then
                    return tonumber(a.index)<tonumber(b.index)
                end
            end
            table.sort(formatInfo, sortFunc)
        end
	end
    return formatInfo
end

-- 消耗钻石的带今日不再提示的确认框
function G_showNewDailyPrompt(costNum, layerNum, content, key, sureFunc)
	local function gotoChargeFun()
		G_goToDialog("gb",layerNum,true)
	end
	if costNum and playerVoApi:getGems()<costNum then
    	smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, layerNum + 1)
    else
        local function checkNeedPrompt()
        	local zoneId=base.curZoneID
            local uid=playerVoApi:getUid()
            local key_storage=zoneId.."@"..uid.."@dailyPrompt".."@"..key
            local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key_storage)
            if valueStr==nil or valueStr=="" then
                return true 
            else
                valueStr = tonumber(valueStr) or 0
                if G_isToday(valueStr)==true then
                    return false
                else
                    return true
                end
            end
        end
		local params = {}
		params.content = content or ""
		params.name = key or nil
		if checkNeedPrompt()==true then
			G_showDailyPromptSmallDialog(layerNum,params,sureFunc)
		else
			if sureFunc then
				sureFunc()
			end
		end
    end
end

function G_addMaskTouch(parent, layerNum, topY, bottomY,ptb)
    local touchNum = ptb.touchNum or 3
    local type = ptb.type or "all"

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
    topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - touchNum)
    topForbidSp:setAnchorPoint(ccp(0,0))
    topForbidSp:setPosition(ccp(0,topY))
    topForbidSp:setVisible(false)
    parent:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
    bottomForbidSp:setTouchPriority(-(layerNum - 1) * 20 - touchNum)
    bottomForbidSp:setAnchorPoint(ccp(0,1))
    bottomForbidSp:setPosition(ccp(0,bottomY))
    bottomForbidSp:setVisible(false)
    parent:addChild(bottomForbidSp)

    if type == "top" then
        bottomForbidSp:setEnabled(false)
    elseif type == "bottom" then
        topForbidSp:setEnabled(false)
    end
end

function G_addLayer(parent, pos, ptb)
    ptb = ptb or {}

    local layer = CCLayer:create()
    layer:setPosition(pos or ccp(0, 0))
    layer:setAnchorPoint(ptb.anchorCcp or ccp(0, 0))
    parent:addChild(layer, ptb.zorder or 0)

    return layer
end

-- 在某个位置添加一个文字说明的小弹框, 锚点是左下角
function G_addSmallTips(parent, pos, str, layerNum, width)
    
    local node = CCNode:create()
    node:setPosition(pos)
    parent:addChild(node, 99)

    local function clickHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isNull(node) == false then
            node:removeFromParentAndCleanup(true)
            node = nil
        end
    end
    local touchSp = G_addScale9Sp(node, ccp(0,0), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_SW*2, G_SH*2), {anchorCcp=ccp(0.5,0.5), childNum=0, callFun=clickHandler, layerNum=layerNum, touchNum=3})
    touchSp:setVisible(false)

    local bgSp = G_addScale9Sp(node, ccp(0,0), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(width or 150, 100), {anchorCcp=ccp(0,0), childNum=1,opacity=180})
    
    local lb = G_addWrapLb(bgSp, ccp(10,10), str, G_getLS(20,16), G_getW(bgSp)-20, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="top", isBold=true})

    bgSp:setContentSize(CCSizeMake(G_getW(bgSp), G_getH(lb)+20))
end

function G_showPrintLogSD(strTb)
    if strTb then
        tipShowSmallDialog:showStrInfo(99,true,true,nil,"log",strTb,nil,20)
    end
end

-- 恭喜获得面板 有动画 
-- 一个奖励居中，多个奖励分行展示，一行5个，最多10个
function G_showRewardGetActionSD(params)
    require "luascript/script/componet/rewardGetActionSD"
    local td=rewardGetActionSD:new()
    params.width = 640 -- 背景尺寸限制
    params.height = 409 -- 背景尺寸限制
    params.bkg = "warLand_getRewardBg.png"
    params.bkgRect = CCRect(0, 0, 640, 409)
    td:init(params)
end

-- 抽奖概率公示 通用面板
-- propList: 需要提前处理道具列表，{{道具item, 产出概率}, {道具item, 产出概率}, {道具item, 产出概率}, ...}
function G_showLotteryPercentSD(ptb,layerNum, parent, propList)
    local layerNum = ptb.layerNum or 99
    local parent = ptb.parent or nil
    local propList = ptb.propList or {}
    require "luascript/script/componet/commonLotteryPercentSD"
    local td = commonLotteryPercentSD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("lotteryPercent"), width = 530, height = 670, propList = propList}
    td:init(initData)
end