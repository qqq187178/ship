--[[
    选择界面选主题后给奖励的界面
]]

selectGetReward=newSmallDialog:new(reward)

function selectGetReward:new(reward)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.reward=FormatItem(reward, true, true)
    return nc
end

function selectGetReward:initContent()
    G_ap("public/lldj/lldj_bigbox_floor_light", 1, true)
    G_ap("public/lldj/lldj_bigbox_open_light", 1, true)
    G_ap("public/lldj/lldj_bigbox_star", 1, true)

    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.contentBg:setOpacity(0)
    self.titleLb:setString("")


    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    local boxSp = G_addSp(self.bgLayer, ccp( self.dialogWidth * 0.5, self.dialogHeight * 1.5), "acLldj_select_box_close.png", { childNum = 10, anchorCcp = ccp(0.5, 0.5)})
    --宝箱掉落
    local ccCall = CCCallFunc:create(function()
        local pos1 = ccp(self.dialogWidth * 0.5, self.dialogHeight * 0.5)

        G_addOneEff(self.bgLayer, pos1, 9, "lldj_bigbox_floor_light", {delay = 0.08, scale=2})
        
        local function acCallback()
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acLldj_select_box_open.png")
            if frame then 
                boxSp:setDisplayFrame(frame)
            end
        end

        local acCallback2 = function()
            --箱子里星星
            local pos2 = ccp(self.dialogWidth * 0.5 - 6, self.dialogHeight * 0.5 + 35 )
            G_addOneEff(self.bgLayer, pos2, 8, "lldj_bigbox_star", {delay = 0.08, scale=2, childNum=20})

            --显示奖励
            local _posY = G_getPy(boxSp) - G_getH(boxSp) - 20
            local iconSize = 100
            local rewardList = self.reward
            local iconPosX={
                {self.bgSize.width/2},
                {self.bgSize.width/2-100,self.bgSize.width/2+100},
                {self.bgSize.width/2-150,self.bgSize.width/2,self.bgSize.width/2+150}
            }
            local listSize = SizeOfTable(rewardList)
            if listSize>3 then
                listSize=3
            end
            local _xIndex=1

            for k,v in pairs(rewardList) do
                G_addItem(self.bgLayer, self.layerNum, pos2, iconSize, v, {anchorCcp=ccp(0.5,0.5), childNum=55, touchNum=5, isShowNum=true})

                _xIndex=_xIndex+1
                if k%3==0 then
                    _xIndex=1
                    _posY=_posY-iconSize-20
                end
            end

        end

        local callFunc=CCCallFunc:create(acCallback)
        local callFunc2=CCCallFunc:create(acCallback2)
        local delay=CCDelayTime:create(0.2)
        local delay2=CCDelayTime:create(0.05)
        local acArr6=CCArray:create()
        acArr6:addObject(delay)
        acArr6:addObject(callFunc)
        acArr6:addObject(delay2)
        acArr6:addObject(callFunc2)
        local seq=CCSequence:create(acArr6)
        self.bgLayer:runAction(seq)

        --打开箱子 
        local pos3 = ccp(self.dialogWidth * 0.5, self.dialogHeight * 0.5 + 30 )
        G_addOneEff(self.bgLayer, pos3, 13, "lldj_bigbox_open_light", {delay = 0.08, scale=2, isOne=true, childNum=20})
        
    end)
    local move=CCMoveTo:create(0.2,ccp(self.dialogWidth * 0.5, self.dialogHeight * 0.5))
    local acArr2=CCArray:create()
    acArr2:addObject(move)
    acArr2:addObject(ccCall)
    local seq1=CCSequence:create(acArr2)
    boxSp:runAction(seq1)


end

function selectGetReward:dispose()
    G_rp("public/lldj/lldj_bigbox_floor_light")
    G_rp("public/lldj/lldj_bigbox_open_light")
    G_rp("public/lldj/lldj_bigbox_star")
end
