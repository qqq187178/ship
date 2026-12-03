
-- 配件精炼活动 精炼记录小界面
acZbjldsRecordSD=newSmallDialog:new()

function acZbjldsRecordSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acZbjldsRecordSD:initContent()

    local startPosY = self.dialogHeight-60 --myRankLb:getPositionY()-myRankLb:getContentSize().height-10

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSize(self.dialogWidth-10,startPosY-20))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,startPosY)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local cellWidth = bgWidth
    local cellHeight = 300
    local logList = acZbjldsVoApi:getAcVo():getLog()
    local cellNum = SizeOfTable(logList)

    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local info = logList[index]
            if info then
                local bg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_pjjl_cellBg.png",CCRect(0, 50, 505, 10),function()end)
                bg:setContentSize(CCSizeMake(bg:getContentSize().width, cellHeight-6))
                bg:setPosition(bgWidth/2, cellHeight/2)
                cell:addChild(bg)

                local recordData = info[1] --新旧数据
                local num = info[2] --精炼次数
                local timestamp = info[3] -- 日期
                local oldData = recordData[1] --旧数据
                local newData = recordData[2] --新数据
                local useStatus = recordData[3]

                --第多少次精炼？
                local statusStr = getlocal("ac_zbjlds_record_giveUp")
                local color = G_ColorRed
                if useStatus == 1 then --保存了
                    statusStr = getlocal("ac_zbjlds_record_save")
                    color = G_ColorYellowPro
                end
                local desLb = G_addLb(bg, ccp( 15, G_getH(bg) - 21), getlocal("ac_zbjlds_record_des", {num}), G_getLS(20,16), { anchorCcp = ccp(0, 0.5)})
                local saveLb = G_addLb(bg, ccp(desLb:getPositionX()+desLb:getContentSize().width, desLb:getPositionY()), statusStr, G_getLS(20,16), { anchorCcp = ccp(0, 0.5), fColor=color})
                --时间
                local timeStr = G_getDateStr(timestamp,false,false)
                G_addLb(bg, ccp( G_getW(bg) - desLb:getPositionX(), desLb:getPositionY()), timeStr, 20, { anchorCcp = ccp(1, 0.5)})

                local iconWidth = 60
                --四个属性
                local posIconX1 = 15
                local posIconY1 = G_getH(bg) - 55
                local posIconX2 = G_getW(bg) * 0.5 + 10

                local ids = {"maxhp", "crit", "anticrit", "accuracy","dmg","evade"}
                --{"maxhp":0.249,"crit":0.153,"anticrit":0.053,"accuracy":0.043,"dmg":0.068,"evade":0.03}

                for id, key in ipairs(ids) do
                    --攻击
                    local attackItem = buffEffectCfg[buffKeyMatchCodeCfg[key]]
                    local posX = posIconX1
                    if id % 2 == 0 then
                        posX = posIconX2
                    end
                    local iconSp = G_addSp(bg, ccp(posX, posIconY1), attackItem.icon,  {anchorCcp=ccp(0, 1)} )
                    local scale = iconWidth/G_getW(iconSp)
                    iconSp:setScale(scale)
                    --名字
                    local lbPosX = G_getPx(iconSp) + iconWidth + 10
                    local lbPosY = G_getPy(iconSp) - 5
                    local nameLb = G_addLb(bg, ccp(lbPosX, lbPosY), getlocal(attackItem.name), G_getLS(20, 17), {anchorCcp=ccp(0, 1)} )
                    --数值
                    --旧的值
                    local lbPosY2 = G_getPy(iconSp) - iconWidth * 0.5 - 5
                    local oldValue = oldData[key] or 0 --旧的值
                    local newValue = newData[key] or 0 --新的值
                    local delValue = newValue - oldValue
                    local showStr = oldValue 
                    ---显示的数值保留小数点后2位
                    -- if key == "dmg" or key == "maxhp" then
                    showStr = ( oldValue * 100 ) .. "%"
                    -- end
                    local oldValueLb = G_addLb(bg, ccp(lbPosX, lbPosY2), showStr, G_getLS(20, 17), {anchorCcp=ccp(0, 1)} )
                    --增加或者减少
                    if delValue ~= 0 then 
                        local offsetShow = nil
                        local offsetColor = nil
                        if delValue > 0 then
                            -- if key == "dmg" or key == "maxhp" then
                                offsetShow = "+" .. G_keepAttributeValue( key, delValue, 2, true, true)
                            -- else 
                            --     offsetShow = "+" .. G_keepAttributeValue(key, delValue,2, false, false)
                            -- end
                            offsetColor = G_ownedColor
                        else 
                            -- if key == "dmg" or key == "maxhp" then
                                offsetShow = G_keepAttributeValue( key, delValue, 2, true, true)
                            -- else 
                            --     offsetShow = G_keepAttributeValue(key, delValue,2, false, false)
                            -- end
                            offsetColor = G_notOwnedColor
                        end
                        G_addLb(bg, ccp( G_getPx(oldValueLb) + G_getW(oldValueLb) + 6, lbPosY2), offsetShow, G_getLS(20, 17),
                             { fColor = offsetColor, anchorCcp=ccp(0, 1)} )
                    end

                    if id % 2 == 0 then 
                        posIconY1 = posIconY1 - iconWidth - 10
                    end
                end

                --精炼强度
                -- local oldStrength = math.ceil((oldData[1]+oldData[2])*800+(oldData[3]+oldData[4])*20) --这是强度计算方法
                -- local newStrength = math.ceil((newData[1]+newData[2])*800+(newData[3]+newData[4])*20) --这是强度计算方法
                local oldStrength = math.floor(((oldData.maxhp or 0) + (oldData.dmg or 0) + (oldData.crit or 0) + (oldData.anticrit or 0)) * 200 + ((oldData.accuracy or 0) + (oldData.evade or 0)) * 550)
                local newStrength = math.floor(((newData.maxhp or 0) + (newData.dmg or 0) + (newData.crit or 0) + (newData.anticrit or 0)) * 200 + ((newData.accuracy or 0) + (newData.evade or 0)) * 550)
                local delStrength = newStrength - oldStrength

                local strengthStr = getlocal("purifying_gsAdd2", { FormatNumber(oldStrength)})
                local strengthLb = G_addLb(bg, ccp(desLb:getPositionX(), 20), strengthStr, G_getLS(20,16), { anchorCcp = ccp(0, 0.5)})
                local color = {}
                if delStrength ~= 0 then
                    local delStr = delStrength
                    local buffStr = nil
                    if delStrength > 0 then --强度增加
                        delStr = "+" .. delStr
                        buffStr = getlocal("ac_zbjlds_record_up")
                        color = {G_ownedColor, G_PropertyColor21}
                    else
                        color = {G_notOwnedColor, G_PropertyColor21}
                    end
                    local delLb = G_addLb(bg, ccp(strengthLb:getPositionX()+strengthLb:getContentSize().width+5, strengthLb:getPositionY()), delStr, G_getLS(20,16), { anchorCcp = ccp(0, 0.5),fColor=color[1]})
                    if buffStr then
                        local posX = delLb:getPositionX()+delLb:getContentSize().width+5
                        G_addWrapLb(bg, ccp(posX, delLb:getPositionY()), buffStr, G_getLS(20,16), bg:getContentSize().width-posX-10, {anchorCcp=ccp(0,0.5), childNum=2, lbTypeV="center", fColor=color[2]})
                    end
                end
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,contentBg:getContentSize().height-5),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    contentBg:addChild(listTv)

end