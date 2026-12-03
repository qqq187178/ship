acLoggingTreeVo = {}

function acLoggingTreeVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acLoggingTreeVo:init(treeNode, cellSp, cfgIdx, isLeft, cellId, treeNode2)
    self.treeNode = treeNode
    local vo = acLoggingVoApi:getAcVo()
    self.treeIdx = cfgIdx
    self.cellId = cellId
    self.cellIdx = cellSp:getTag()
    self.isUnlock = acLoggingVoApi:cellIsUnLock(cellId)
    local treeState = acLoggingVoApi:getTreeStateById(self.cellIdx)
    if self.isUnlock==false then
        treePic = "logging_tree_cut_gray.png"
    else
        treePic = "logging_tree_cut1.png"
    end
    self.treeSp=G_addSp(treeNode, ccp(0,0), treePic, {anchorCcp=ccp(0.5,0.5), childNum=9999-math.ceil(G_getPy(cellSp))})
    self.treeSp2=G_addSp(treeNode2, ccp(0,0), "logging_tree_gen.png", {anchorCcp=ccp(0.5,0.5), childNum=9999-math.ceil(G_getPy(cellSp))})
    local sx = G_getPx(cellSp)+G_getW(cellSp)*0.5
    local sy = G_getPy(cellSp)+G_getH(cellSp)*0.5
    self.treeSp:setPosition(sx, sy)
    self.treeSp2:setPosition(sx, sy)
    self.treeSp:setVisible(treeState==1)
    self.treeSp2:setVisible(treeState==2)

    self.canCut = treeState==1
    self.rect = CCRect(sx-40, sy-30, 90, 140)
    local buildCfg = acLoggingVoApi:getCfg2().allBuilds[isLeft and 3 or 4]
    self.endPos=ccp(buildCfg.x, buildCfg.y)
    self.getNum = acLoggingVoApi:getCutTreeNum()
end

-- 检测砍树
function acLoggingTreeVo:checkCutTree(rect)
    if self.isUnlock==true and self.canCut and Math_checkIntersectsRect(rect, self.rect)==true then
        print("砍到树了")
        self:cutEff()
        return true
    end
end

-- 砍树动画
function acLoggingTreeVo:cutEff()
    self.canCut = false
    -- 播动画
    self.treeSp:setOpacity(0)
    self.treeSp2:setVisible(true)
    G_addOneEff(self.treeSp, ccp(0,0), 13, "logging_tree_cut", {anchorCcp=ccp(0,0), delay = 0.1, isOne=true, isblend=false, callBack=function()
        self.treeSp:setVisible(false)
        self.treeSp:setOpacity(255)
        -- self.treeSp2:setVisible(true)
        self:randomRewardJump(self.getNum)
    end})
    -- 掉落
end

-- 树恢复
function acLoggingTreeVo:huiFu(isUnlock)
    if isUnlock==true then
        self.isUnlock = true
    end
    if self.isUnlock==true then
        self.canCut = true
        self.treeSp:setVisible(true)
        self.treeSp:initWithSpriteFrameName("logging_tree_cut1.png")
        self.treeSp2:setVisible(false)
    end
end

--掉落奖励动画
function acLoggingTreeVo:randomRewardJump(rnum)
    local inum, imax = 1, 5
    local narr = {} --拆分奖励数量
    if rnum >= imax then
        inum = imax
        local n = math.floor(rnum / inum)
        local m = math.floor(rnum % inum)
        for i = 1, inum do
            narr[i] = n
            if i <= m then
                narr[i] = narr[i] + 1
            end
        end
    else
        inum = rnum
        for i = 1, inum do
            narr[i] = 1
        end
    end

    --随机弹跳位置
    local rposList = {0, 8, 15, 25, 40, 50, 65, 35, 40, 45, 50, 55, 60, -8, -15, -25, -40, -50, -65, -35, -40, -45, -50, -55, -60}
    local ridx, pv, jnum = 0, 0, 0
    for k, v in pairs(narr) do
        ridx = math.ceil(math.random() * #rposList)
        ridx = math.max(ridx, 1)
        pv = table.remove(rposList, ridx)

        -- self:doCoinAnim(v, pv, rnum)
        self:doRewardRandomJumpAnim(v, pv)
    end
end

function acLoggingTreeVo:addAnim(ricon, rnum)
    local px, py = G_getPx(ricon), G_getPy(ricon, rnum)
    ricon:stopAllActions()
    ricon:removeFromParentAndCleanup(true)
    ricon = nil

    local powerLb = G_addBMLb(self.treeNode, ccp(px, py), "+"..rnum, G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0, 0.5), scale = 0.5*0.3, zorder = 9})
    powerLb:setOpacity(0)
    local arr = CCArray:create()
    arr:addObject(CCSpawn:createWithTwoActions(CCSpawn:createWithTwoActions(CCScaleTo:create(7/30, 0.5),CCFadeTo:create(7/30, 250)),CCMoveBy:create(7/30, ccp(0,20))))
    arr:addObject(CCMoveBy:create(14/30, ccp(0,-20)))
    arr:addObject(CCDelayTime:create(10/30))
    arr:addObject(CCCallFunc:create(function (...)
        powerLb:stopAllActions()
        powerLb:removeFromParentAndCleanup(true)
        powerLb = nil
    end))
    powerLb:runAction(CCSequence:create(arr))
end

-- 效果1 直接出现然后飞过去
function acLoggingTreeVo:doCoinAnim(rnum, rposx)
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_getPx(self.treeSp), G_getPy(self.treeSp)
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100
    local endPos = self.endPos

    local rpic = "acLogging_p2.png"
    local ricon = G_addSp(self.treeNode, destPos3, rpic, {anchorCcp = Anchor.MiddleCenter, scale = 0.5, zorder = 102, opacity = 255})
    -- local riconDot = G_addSp(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPDot.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, zorder = 6, opacity = 255,childNum = -1})
    local riconLine = G_addSp(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "acLogging_p2.png", {anchorCcp = ccp(0.5,0.9), scale = 1, zorder = 6, opacity = 0,childNum = -1})
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    riconLine:setBlendFunc(blendFunc)
    -- riconDot:setBlendFunc(blendFunc)

    local lineRotate = -math.deg(math.asin((destPos3.x-endPos.x)/math.sqrt((destPos3.x-endPos.x)*(destPos3.x-endPos.x)+(destPos3.y-endPos.y)*(destPos3.y-endPos.y))))
    riconLine:setRotation(lineRotate)
    riconLine:setScaleY(0)
    local arr = CCArray:create()
    local ccDelay = CCDelayTime:create(math.random() * 0.4 + 0.1)
    arr:addObject(ccDelay)
    arr:addObject(CCCallFunc:create(function (...)
        riconLine:setOpacity(150)
    end))
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(15/30, endPos)))

    arr:addObject(CCFadeOut:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        self:addAnim(ricon, rnum)
    end))
    ricon:runAction(CCSequence:create(arr))

    local arr1 = CCArray:create()
    arr1:addObject(ccDelay)
    arr1:addObject(CCScaleTo:create(5/30, 1, 0.75))
    arr1:addObject(CCDelayTime:create(5/30))
    arr1:addObject(CCScaleTo:create(5/30, 1, 0))
    riconLine:runAction(CCSequence:create(arr1))
end

-- 效果2 弹跳几下飞过去
function acLoggingTreeVo:doRewardRandomJumpAnim(rnum, rposx)
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_getPx(self.treeSp), G_getPy(self.treeSp)
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100
    local endPos = self.endPos

    local rpic = "acLogging_p2.png"
    local ricon = G_addSp(self.treeNode, ccp(startPosX, startPosY), rpic, {anchorCcp = Anchor.MiddleCenter, scale = 0.5, zorder = 102, opacity = 0})
    local arr = CCArray:create()

    local bezier1 = ccBezierConfig()
    bezier1.controlPoint_1 = ccp(startPosX + (destPos1.x - startPosX) * 0.5, startPosY + jumpHeight)
    bezier1.controlPoint_2 = bezier1.controlPoint_1
    bezier1.endPosition = destPos1

    local bezier2 = ccBezierConfig()
    bezier2.controlPoint_1 = ccp(destPos1.x + (destPos2.x - destPos1.x) * 0.5, destPos1.y + jumpHeight * 0.35)
    bezier2.controlPoint_2 = bezier2.controlPoint_1
    bezier2.endPosition = destPos2

    local bezier3 = ccBezierConfig()
    bezier3.controlPoint_1 = ccp(destPos2.x + (destPos3.x - destPos2.x) * 0.5, destPos2.y + jumpHeight * 0.15)
    bezier3.controlPoint_2 = bezier3.controlPoint_1
    bezier3.endPosition = destPos3

    arr:addObject(CCDelayTime:create(math.random() * 0.4))
    arr:addObject(CCCallFunc:create(function (...)
        ricon:setOpacity(255)
    end))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.4, bezier1)))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.3, bezier2)))
    if math.random(1, 2) == 2 then
        arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.2, bezier3)))
    end
    arr:addObject(CCDelayTime:create(0.5))
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(0.5, endPos)))
    local fdar = {0.15, 0.2, 0.25, 0.3}

    arr:addObject(CCFadeOut:create(fdar[math.random(1, #fdar)]))
    arr:addObject(CCCallFunc:create(function (...)
        self:addAnim(ricon, rnum)
    end))

    ricon:runAction(CCSequence:create(arr))
end
