import { useEffect, useState, useRef } from 'react'
import '../css/experience.css'

{/* Describes the structure of an object */ }

interface Counts {
    years: number
    events: number
    team: number
}

function Experience() {

    {/* The State must follow the Counts structure */ }
    const [counts, setCounts] = useState<Counts>({
        years: 0,
        events: 0,
        team: 0
    })

    const sectionRef = useRef<HTMLDivElement | null>(null)

    const hasAnimated = useRef<boolean>(false)

    useEffect(() => {
        const observer = new IntersectionObserver((entries) => {
            if (entries[0].isIntersecting && !hasAnimated.current) {
                startCounting()
                hasAnimated.current = true
            }
        }, { threshold: 0.5 })

        if (sectionRef.current) {
            observer.observe(sectionRef.current)
        }

        return () => observer.disconnect()
    }, [])

    const startCounting = () => {
        let start = 0

        const interval = setInterval(() => {
            start += 1

            setCounts({
                years: Math.min(start, 5),
                events: Math.min(start * 1, 100),
                team: Math.min(start, 98)
            })

            if (start >= 115) clearInterval(interval)
        }, 20)
    }



    return (
        <div className='experience-container' ref={sectionRef}>

            <div className='experience-box'>
                <span>{counts.years}+</span>
                <p>YEARS EXPERIENCE</p>
            </div>

            <div className='experience-box'>
                <span>{counts.events}+</span>
                <p>HAPPY CLIENTS</p>
            </div>

            <div className='experience-box'>
                <span>{counts.team}%</span>
                <p>CLIENT SATISFACTION</p>
            </div>

        </div>
    )
}

export default Experience